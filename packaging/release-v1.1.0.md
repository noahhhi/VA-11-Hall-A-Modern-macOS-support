## English

This update changes how the runner is installed and removed. It uses the same Universal runner and Steamworks library as the final v1.0.0 ZIP.

Install VA-11 Hall-A from Steam first, then quit the game before installing. Paste this line into Terminal:

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.0/install-online.sh' -o "$d/install-online.sh"; /bin/bash "$d/install-online.sh")
```

The downloader verifies the ZIP's SHA-256 before running the installer. For manual installation, extract `VA-11-Hall-A-64bit-universal.zip` and run `bash ./install.sh` or double-click the included `.command` file. To uninstall, run `bash ./uninstall.sh` from the ZIP, or use the standalone `uninstall.sh` asset. Saves are retained.

- Finds external Steam libraries using Steam's current library index.
- Fixes rollback after signing failures and removes installer-added files when restoring the original runner.
- Preserves the original signature when available and still supports legacy backups.

Known runner limitation: the Steam track `last_call` failed to decode when entering the bar in testing. The track's Ogg container includes both Vorbis audio and Theora video. This installer update does not change audio decoding.

Requires macOS 11 or later, on Apple Silicon or Intel, and a Steam copy of the game (AppID 447530). No game files are included. The [v1.0.0 release](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/tag/v1.0.0) and its original downloads remain available.

## 简体中文

本次更新安装与卸载流程，沿用 v1.0.0 最后一次发布的 ZIP 中的 Universal runner 和 Steamworks 运行库。

先通过 Steam 安装游戏并退出，再把以下命令粘贴到「终端」：

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.0/install-online.sh' -o "$d/install-online.sh"; /bin/bash "$d/install-online.sh")
```

下载器验证 ZIP 的 SHA-256 后才运行安装脚本。也可以解压 `VA-11-Hall-A-64bit-universal.zip`，运行 `bash ./install.sh` 或双击其中的 `.command`。卸载可运行 ZIP 内的 `bash ./uninstall.sh`，也可单独下载 `uninstall.sh`。卸载不会删除存档。

- 支持按 Steam 新版库索引发现外置游戏库。
- 修复签名失败后的回滚，并在恢复原版 runner 时清理安装程序添加的文件。
- 有原签名时会恢复原签名，仍兼容旧版留下的备份。

已知 runner 限制：测试进入酒吧场景时，Steam 版的 `last_call` 曲目解码失败。该 Ogg 同时封装 Vorbis 音频和 Theora 视频。本次安装器更新未改变音频解码。

需要 macOS 11 或更高版本（Apple Silicon 或 Intel）和 Steam 正版游戏（AppID 447530）。不包含游戏文件。[v1.0.0](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/tag/v1.0.0) 及其原下载资产仍然保留。
