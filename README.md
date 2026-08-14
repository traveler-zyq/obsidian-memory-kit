# Obsidian Memory Kit

Windows 上给 Obsidian 用的**记忆库骨架**：日轻总结、周升级归档、长期记忆模板，以及可检查的 Agent 防呆规则。

脚本只负责建目录、镜像 Markdown、写出当天/当周骨架。语义筛选和记忆升级仍由你在对话里完成。

本仓库是从私人 vault **抽出并脱敏**后的通用副本。不要把含聊天原文、证件、成绩、论文原始表的整库推到 GitHub。

## 布局

```text
templates/     五份 Markdown 模板
scripts/       日/周 PowerShell 脚本
rules/         Agent 硬性禁止项（可检查）
examples/      建议的 vault 目录结构
```

## 建议的 vault 结构

见 `examples/vault-layout.md`。核心节奏：

1. 入口材料可以粗糙（聊天、摘录、临时想法）
2. 每天生成一份轻总结草稿
3. 每周把稳定事实、偏好、决策、可复用方法升级进长期记忆

## 脚本

两个脚本都带 UTF-8 BOM，可在 Windows PowerShell 5.1 下跑中文路径。

**每日轻总结**（建议计划任务 23:30）：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "scripts\daily_light_summary.ps1" `
  -VaultRoot "D:\path\to\your-vault" `
  -MemorySourceDirs @("D:\path\to\codex\memory","D:\path\to\claude\memory")
```

**每周升级归档**（建议周日 23:45）：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "scripts\weekly_upgrade_archive.ps1" `
  -VaultRoot "D:\path\to\your-vault"
```

也可用环境变量 `OBSIDIAN_VAULT` 代替 `-VaultRoot`。可选 `-HookScript` 在骨架写完后调用你自己的同步脚本。

未传 `-MemorySourceDirs` 时，每日脚本只写总结骨架，不镜像任何目录。

## 计划任务示例

```powershell
$kit = "D:\path\to\obsidian-memory-kit"
$vault = "D:\path\to\your-vault"

schtasks /Create /TN "ObsidianDailyLightSummary" /SC DAILY /ST 23:30 /F `
  /TR "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$kit\scripts\daily_light_summary.ps1`" -VaultRoot `"$vault`""

schtasks /Create /TN "ObsidianWeeklyUpgradeArchive" /SC WEEKLY /D SUN /ST 23:45 /F `
  /TR "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$kit\scripts\weekly_upgrade_archive.ps1`" -VaultRoot `"$vault`""
```

## License

MIT。见 `LICENSE`。
