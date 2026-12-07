## English

This update fixes playback for embedded Ogg tracks such as `last_call` that contain both Vorbis audio and Theora video. The runner reads the audio in memory and does not modify the game's files.

Installation and uninstallation both have a one-line curl command. Install the game from Steam first and quit it before running either command.

### Install with curl

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/install-online.sh' -o "$d/install-online.sh"; /bin/bash "$d/install-online.sh")
```

The installer verifies the Release ZIP's SHA-256 before applying the patch.

### Uninstall with curl

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/uninstall.sh' -o "$d/uninstall.sh"; /bin/bash "$d/uninstall.sh")
```

This downloads only the standalone uninstaller. Uninstalling restores the original Steam runner from the backup and keeps your saves.

For manual use, extract `VA-11-Hall-A-64bit-universal.zip` and run `bash ./install.sh` or `bash ./uninstall.sh`. You can also download the standalone `uninstall.sh` and run `bash ~/Downloads/uninstall.sh`.

Requires macOS 11 or later on Apple Silicon or Intel and the Steam version of the game (AppID 447530). No game files are included. [Older releases](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases) and their downloads are still available.

## 简体中文

本次修复 `last_call` 等内嵌 Ogg 曲目无法播放的问题。这些曲目同时包含 Vorbis 音频和 Theora 视频。Runner 在内存中读取音轨，不改动游戏文件。

安装和卸载均可用一条 curl 命令完成。请先通过 Steam 安装游戏，并在执行下列任一命令前退出游戏。

### curl 一键安装

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/install-online.sh' -o "$d/install-online.sh"; /bin/bash "$d/install-online.sh")
```

安装脚本会验证 Release ZIP 的 SHA-256，再应用补丁。

### curl 一键卸载

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/uninstall.sh' -o "$d/uninstall.sh"; /bin/bash "$d/uninstall.sh")
```

卸载只下载独立脚本。它会从备份恢复原版 Steam runner，并保留存档。

也可解压 `VA-11-Hall-A-64bit-universal.zip`，手动运行 `bash ./install.sh` 或 `bash ./uninstall.sh`，或者单独下载 `uninstall.sh` 后运行 `bash ~/Downloads/uninstall.sh`。

需要 macOS 11 或更高版本（Apple Silicon 或 Intel）及 Steam 版游戏（AppID 447530）。安装包不包含游戏文件。[旧版及其下载](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases)继续保留。
