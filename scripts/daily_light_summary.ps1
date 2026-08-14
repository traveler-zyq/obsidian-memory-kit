[CmdletBinding()]
param(
    [string]$VaultRoot,
    [string]$TemplateRoot,
    [string[]]$MemorySourceDirs = @(),
    [string]$HookScript
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

if ([string]::IsNullOrWhiteSpace($VaultRoot)) {
    $VaultRoot = $env:OBSIDIAN_VAULT
}
if ([string]::IsNullOrWhiteSpace($VaultRoot)) {
    throw 'Set -VaultRoot or environment variable OBSIDIAN_VAULT.'
}
if (-not (Test-Path -LiteralPath $VaultRoot)) {
    throw "VaultRoot does not exist: $VaultRoot"
}

if ([string]::IsNullOrWhiteSpace($TemplateRoot)) {
    $TemplateRoot = Join-Path $PSScriptRoot '..\templates'
}
$TemplateRoot = (Resolve-Path -LiteralPath $TemplateRoot).Path
$TemplateFile = Join-Path $TemplateRoot 'daily-light-summary.md'
if (-not (Test-Path -LiteralPath $TemplateFile)) {
    throw "Daily template missing: $TemplateFile"
}

$Today = Get-Date -Format 'yyyy-MM-dd'
$Year = Get-Date -Format 'yyyy'
$OutDir = Join-Path $VaultRoot "02_周期总结\每日轻总结\$Year"
$OutFile = Join-Path $OutDir ($Today + '_每日轻总结.md')
$MirrorDir = Join-Path $VaultRoot '00_入口收集\AI原始记忆镜像'

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
New-Item -ItemType Directory -Force -Path $MirrorDir | Out-Null

function Test-PathContainedBy {
    param([string]$Child, [string]$Parent)
    $childFull = [System.IO.Path]::GetFullPath($Child).TrimEnd('\')
    $parentFull = [System.IO.Path]::GetFullPath($Parent).TrimEnd('\')
    return $childFull.Equals($parentFull, [StringComparison]::OrdinalIgnoreCase) -or
        $childFull.StartsWith($parentFull + '\', [StringComparison]::OrdinalIgnoreCase)
}

$VaultFull = [System.IO.Path]::GetFullPath($VaultRoot)
foreach ($Source in $MemorySourceDirs) {
    if ([string]::IsNullOrWhiteSpace($Source)) { continue }
    if (-not (Test-Path -LiteralPath $Source)) { continue }
    $SourceFull = [System.IO.Path]::GetFullPath($Source)
    if ((Test-PathContainedBy $SourceFull $VaultFull) -or (Test-PathContainedBy $VaultFull $SourceFull) -or (Test-PathContainedBy $MirrorDir $SourceFull) -or (Test-PathContainedBy $SourceFull $MirrorDir)) {
        Write-Warning "Skip memory source that overlaps the vault or mirror directory: $SourceFull"
        continue
    }
    $Name = Split-Path $Source -Parent | Split-Path -Leaf
    if ([string]::IsNullOrWhiteSpace($Name)) { $Name = Split-Path $Source -Leaf }
    $Target = Join-Path $MirrorDir $Name
    New-Item -ItemType Directory -Force -Path $Target | Out-Null
    Get-ChildItem -LiteralPath $Source -Recurse -File -Filter '*.md' -ErrorAction SilentlyContinue | ForEach-Object {
        $Relative = $_.FullName.Substring($Source.Length).TrimStart('\')
        $Dest = Join-Path $Target $Relative
        New-Item -ItemType Directory -Force -Path (Split-Path $Dest -Parent) | Out-Null
        Copy-Item -LiteralPath $_.FullName -Destination $Dest -Force
    }
}

if (-not (Test-Path -LiteralPath $OutFile)) {
    $Content = [System.IO.File]::ReadAllText($TemplateFile, [System.Text.UTF8Encoding]::new($true))
    $Content = $Content.Replace('{{date}}', $Today)
    $utf8Bom = [System.Text.UTF8Encoding]::new($true)
    [System.IO.File]::WriteAllText($OutFile, $Content.TrimEnd() + [Environment]::NewLine, $utf8Bom)
}

Write-Output $OutFile

if (-not [string]::IsNullOrWhiteSpace($HookScript)) {
    if (-not (Test-Path -LiteralPath $HookScript)) {
        Write-Output ("HookScript missing, skipped: " + $HookScript)
    } else {
        try {
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $HookScript
        } catch {
            Write-Output ('hook failed: ' + $_.Exception.Message)
        }
    }
}
