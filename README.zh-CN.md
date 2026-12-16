# Codex Token HUD

给 **Windows 上的 ChatGPT / Codex 桌面端** 用的 token 用量悬浮条，外加一个离线的 HTML 统计看板（按会话 / 轮次 / 请求统计输入、输出、缓存和上下文）。

[English](README.md)

![HUD](docs/screenshots/hud.png)
![Dashboard](docs/screenshots/dashboard.png)

## 功能

- **Magpie 费用**：右键 →「费用来源」→「Magpie」，可按模型查看 Magpie 导出的当前 Codex 会话美元费用和请求数。默认「自动」优先使用有记录的 CC Switch，再查询 Magpie。费用卡片打开时，Magpie 数据约每 30 秒在后台刷新。
- **悬浮状态条**：显示模型、输出速度、累计 token、缓存命中率、上下文占比，样式对齐 DSH 的状态条。
- **运行状态与今日费用**。显示本轮计时和工具等待状态，连续 120 秒没有事件时提示疑似停滞。CC Switch 费用按本地日期和渠道汇总。
- **跟随对话切换**。优先通过 Windows UI 自动化读取前台标题，必要时使用 OCR。小窗缓存最近 12 个本地会话。
- **只在前台显示**：ChatGPT/Codex 不是当前前台窗口或被最小化时自动隐藏。
- **透明 / 半透明**：逐像素 alpha 的分层窗口，默认带一层半透明底（可关），文字始终可读。
- **宽度自适应**：按文字实测宽度自动伸缩，`ccs-dp/cc/deepseek-v4.1-flash` 这种长模型名不会溢出。
- **可拖动、可固定**：整条都能拖，右键任意位置出菜单，「固定位置」后锁定。
- **与 PowerShell 窗口解耦**：`start.cmd` 通过 `launch.vbs` / `wscript.exe` 启动，关闭任何 PowerShell 或命令行窗口都不会结束悬浮条。
- **CC Switch 会话费用**：悬停可查看本次会话各模型的请求数和已记录美元费用。此功能只读本机 `%USERPROFILE%\.cc-switch\cc-switch.db`。点击速度、Token 或上下文可查看详情，点击卡片外即可收起。
- **窗口大小预设**：右键 →「窗口大小」（85% / 100% / 115% / 130%），同时缩放悬浮条和费用小窗，选择会保存。
- **应用重启后自动恢复**：ChatGPT/Codex 退出后 HUD 只隐藏不退出，应用再次启动时立刻重新显示；登录时由开机启动项拉起。
- **离线看板**：`update.cmd` 解析本地会话日志，生成自包含的 `index.html`，按会话 / 轮次 / 请求展示输入、输出、缓存命中、上下文窗口占比和速度。

## 环境要求

- Windows 10/11。
- ChatGPT 桌面端（带 Codex 的那个，包名 `OpenAI.Codex`）。
- Windows PowerShell 5.1（系统自带）。
- 可选：Node.js 18+（只有 HTML 看板需要）。
- 可选安装对应界面语言的 Windows OCR 语言包。读取压缩历史记录的明细需要将 zstd.exe 加入 PATH。

## 安装

1. 从 Releases 下载最新的 `CodexTokenHUD-*.zip` 并解压。
2. 双击 `install.cmd`（或运行 `powershell -ExecutionPolicy Bypass -File .\install.ps1`）。
3. 程序安装到 `%LOCALAPPDATA%\CodexTokenHUD`，创建开始菜单快捷方式，并开启开机自启。

从源码安装：

```powershell
git clone <repo-url>
cd codex-token-hud
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

安装参数：`-NoStartup`、`-NoLaunch`、`-DesktopShortcut`、`-InstallDir <路径>`。

## 使用

切到 ChatGPT/Codex 窗口，状态条就会出现。右键状态条：

| 菜单项 | 作用 |
| --- | --- |
| 固定位置 | 锁定当前坐标，禁止拖动 |
| 跟随 Codex 窗口 | 停靠到 Codex 窗口右上角 |
| 半透明背景 | 切换半透明底（关闭后纯透明） |
| 开机自启（与 ChatGPT 一起） | 开关开机自启 |
| 立即刷新 | 立刻重读当前会话 |
| 打开统计看板 | 打开 HTML 统计页 |
| 退出 | 关闭悬浮条 |

ChatGPT/Codex 不在前台时状态条自动隐藏；ChatGPT 退出后继续在后台等待，再次打开应用时恢复显示。

看板：运行 `%LOCALAPPDATA%\CodexTokenHUD\update.cmd`，或右键状态条选「打开统计看板」。

## 原理

- 小窗从 %USERPROFILE%\.codex 读取以下本机会话数据。
  - `sessions/**/*.jsonl`：每次请求的 `token_usage_record`（旧日志回退到 `token_count`）。
  - `session_index.jsonl`：会话 id 与标题的映射，用于 OCR 匹配。
  - sqlite/codex.db 提供桌面端会话目录。小窗可以识别 ChatGPT 云端会话标题，目录本身不包含 Token 和费用明细。
- 绘制用分层窗口 + `UpdateLayeredWindow` 逐像素 alpha；不注入、不修改 Codex 应用。
- 不联网、不上报、不写入 Codex 目录，只读取日志和写自己的配置。

## 限制

- 仅支持 Windows，且面向 ChatGPT/Codex 桌面端。
- 同名或截断标题可能无法识别。云端会话缺少本地明细时会提示用量不可用。官方渠道金额是用量估算，不能视为订阅扣费。
- 看板是事后统计，需要运行 `update.cmd` 刷新。
- Codex 会话格式可能随版本变化；解析做了容错，但不保证永远兼容。

## 卸载

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

会停止进程、删除开机自启项和快捷方式，并删除 `%LOCALAPPDATA%\CodexTokenHUD`（加 `-KeepFiles` 可保留文件）。

## 构建

```powershell
# 重新生成看板（需要 Node.js）
node .\src\dashboard\build.mjs

# 生成 dist/ 下的发布 zip
powershell -ExecutionPolicy Bypass -File .\build-release.ps1 -Version 1.0.0
```

## 许可

MIT
