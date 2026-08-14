# 脚本说明

- `daily_light_summary.ps1`：按年目录写出当天「每日轻总结」骨架；可选地把若干 `memory` 目录里的 `.md` 镜像到 vault 的入口收集区。
- `weekly_upgrade_archive.ps1`：按 ISO 周写出「每周升级归档」骨架，并链到近 8 天的每日轻总结。

两个脚本只建骨架。已存在的当日/当周文件不会被覆盖。

## 参数

| 参数 | 说明 |
|---|---|
| `-VaultRoot` | Obsidian 库根目录。也可用环境变量 `OBSIDIAN_VAULT` |
| `-TemplateRoot` | 模板目录，默认本仓库 `templates\` |
| `-MemorySourceDirs` | 仅每日脚本。要镜像的 Markdown 源目录列表 |
| `-HookScript` | 骨架写完后可选调用的额外 `.ps1` |

含中文的 `.ps1` 必须保持 **UTF-8 带 BOM**。
