[CmdletBinding()]
param(
    [string]$VaultRoot,
    [string]$TemplateRoot,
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
$TemplateFile = Join-Path $TemplateRoot 'weekly-upgrade-archive.md'
if (-not (Test-Path -LiteralPath $TemplateFile)) {
    throw "Weekly template missing: $TemplateFile"
}

$Now = Get-Date
$Calendar = [System.Globalization.CultureInfo]::InvariantCulture.Calendar
$MondayBasedDow = ([int]$Now.DayOfWeek + 6) % 7
$IsoThursday = $Now.Date.AddDays(3 - $MondayBasedDow)
$Year = $IsoThursday.ToString('yyyy')
$Week = $Calendar.GetWeekOfYear($Now, [System.Globalization.CalendarWeekRule]::FirstFourDayWeek, [DayOfWeek]::Monday)
$WeekName = '{0}-W{1:00}' -f $Year, $Week
$OutDir = Join-Path $VaultRoot "02_周期总结\每周升级归档\$Year"
$OutFile = Join-Path $OutDir ($WeekName + '_每周升级归档.md')
$DailyParent = Join-Path $VaultRoot '02_周期总结\每日轻总结'

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$DailyNotes = @()
if (Test-Path -LiteralPath $DailyParent) {
    $DailyNotes = Get-ChildItem -LiteralPath $DailyParent -Recurse -File -Filter '*.md' |
        Where-Object { $_.LastWriteTime -ge $Now.AddDays(-8) } |
        Sort-Object LastWriteTime
}

if (-not (Test-Path -LiteralPath $OutFile)) {
    if ($DailyNotes.Count -gt 0) {
        $Links = ($DailyNotes | ForEach-Object {
            $relYear = $_.Directory.Name
            '- [[' + '02_周期总结/每日轻总结/' + $relYear + '/' + $_.BaseName + '|' + $_.BaseName + ']]'
        }) -join [Environment]::NewLine
    } else {
        $Links = '- 暂无每日轻总结'
    }
    $Content = [System.IO.File]::ReadAllText($TemplateFile, [System.Text.UTF8Encoding]::new($true))
    $Content = $Content.Replace('{{week}}', $WeekName).Replace('{{daily_links}}', $Links)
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
