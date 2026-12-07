# Release usage notes / Release 使用说明

## Universal architecture / 通用架构

The runner contains both `arm64` and `x86_64`. macOS selects the native slice automatically. On Apple Silicon, quit the game and use Finder **Get Info → Open using Rosetta** to test `x86_64`; disable it to return to native `arm64`. Native mode is recommended.

Runner 同时包含 `arm64` 与 `x86_64`。macOS 默认自动选择原生架构。在 Apple Silicon 上，如需测试 `x86_64`，退出游戏后在 Finder 的 **显示简介 → 使用 Rosetta 打开** 中切换；取消勾选恢复原生 `arm64`。日常使用推荐原生模式。

The release ZIP includes Valve's official Universal Steamworks runtime. Steam achievements use the public Steamworks API.

Release ZIP 包含 Valve 官方 Universal Steamworks 运行库，Steam 成就通过公开 Steamworks API 工作。

## Install and uninstall / 安装与卸载

Quit the game before installing or uninstalling. The recommended curl commands are in the [v1.1.1 release notes](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/tag/v1.1.1). For manual use, extract the Release ZIP and run `bash ./install.sh` or `bash ./uninstall.sh`. You can also download the standalone `uninstall.sh` and run `bash ~/Downloads/uninstall.sh`. Uninstalling restores the original Steam runner and keeps your saves.

请在安装或卸载前退出游戏。推荐的 curl 命令见 [v1.1.1 发布说明](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/tag/v1.1.1)。也可解压 Release ZIP，手动运行 `bash ./install.sh` 或 `bash ./uninstall.sh`，或单独下载卸载脚本后运行 `bash ~/Downloads/uninstall.sh`。卸载会恢复原版 Steam runner 并保留存档。
