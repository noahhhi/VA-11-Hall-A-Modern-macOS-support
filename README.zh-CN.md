# VA-11 Hall-A macOS 64 位 Runner

[![macOS builds](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/actions/workflows/build-macos.yml/badge.svg)](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/actions/workflows/build-macos.yml)

<p align="center">
  <a href="README.md">English</a> |
  <a href="README.zh-CN.md">简体中文</a>
</p>

为 macOS Steam 版《VA-11 Hall-A：赛博朋克酒保行动》提供的原生 64 位 runner，基于开源的 GameMaker Studio 1.4 runner [Butterscotch](https://github.com/ButterscotchRunner/Butterscotch) 构建。它替换游戏自带的 32 位 `Mac_Runner`——在 macOS 10.15 Catalina 及以后的系统上无法启动。

当前参考测试环境：Apple Silicon Mac，macOS 27.0，Steam 版 VA-11 Hall-A（AppID 447530，`game.ios` 字节码 v15）。启动、调酒、设置面板（音量 / 扫描线 / 全屏）与存档读写均已通过本机测试。

<p align="center">
  <img src="docs/images/apple-silicon-native.png" alt="VA-11 Hall-A 在 Apple Silicon 上原生运行，活动监视器将进程种类显示为 Apple" width="900">
  <br>
  <em>原生支持 Apple Silicon（arm64）——活动监视器将运行中的游戏识别为“Apple”进程。</em>
</p>

> **说明：** 安装包只包含修复组件。你需要在 Steam 上拥有 VA-11 Hall-A；本仓库不包含也不分发任何游戏。

## 系统要求

- macOS 11 或更高版本，Apple Silicon（arm64）或 64 位 Intel（x86_64）
- 已通过 Steam 安装 VA-11 Hall-A（默认位置：`~/Library/Application Support/Steam/steamapps/common/VA-11 HALL-A/`）

## curl 一键安装（推荐）

先通过 Steam 安装游戏。如果游戏正在运行，请先退出，然后在「终端」粘贴以下命令：

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/install-online.sh' -o "$d/install-online.sh"; /bin/bash "$d/install-online.sh")
```

脚本会下载固定版本的 Release ZIP、验证 SHA-256，再安装原生 Universal runner 和 Valve 的 Steamworks 运行库。它会在 Steam 库中查找游戏，并把恢复备份放在 app 旁边。无需安装 Xcode 命令行工具。完成后照常从 Steam 启动游戏。

### 手动安装

从 [GitHub Releases](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases) 下载并解压 `VA-11-Hall-A-64bit-universal.zip`，在终端进入解压目录后运行：

```sh
bash ./install.sh
```

也可以双击 `Install VA-11 Hall-A 64bit.command`。如果脚本没有找到游戏，可直接传入 app 路径：

```sh
bash ./install.sh "/路径/VA-11 Hall-A Cyberpunk Bartender Action.app"
```

如安装出错，可在 [GitHub Issues](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/issues) 附上终端输出。安装脚本会在本机重新签名。如果 macOS 阻止首次打开，请前往 **系统设置 → 隐私与安全性**，对此应用选择 **仍要打开**。

## 存档与 Steam 云同步

存档格式与原版兼容，写入 `~/Library/Application Support/VA_11_Hall_A/saves/`。安装器只会迁移目标目录中尚不存在的旧存档，不会覆盖已有进度；从 Steam 启动时，由游戏发行商配置的 AutoCloud 负责上传与下载。

## curl 一键卸载（推荐）

先退出游戏，然后在「终端」粘贴以下命令：

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/uninstall.sh' -o "$d/uninstall.sh"; /bin/bash "$d/uninstall.sh")
```

此命令只下载独立卸载脚本。脚本会从备份恢复原版 runner 并保留存档。如果旧版备份不含原签名，脚本会给恢复后的 app 应用临时签名。卸载恢复的原版 32 位 runner 在现代 macOS 上仍无法运行。

### 手动卸载

在解压目录中运行 `bash ./uninstall.sh`，或单独下载 [`uninstall.sh`](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/uninstall.sh) 后执行：

```sh
bash ~/Downloads/uninstall.sh
```

如果脚本没有找到游戏，可用引号传入 app 路径。例如在解压目录中运行 `bash ./uninstall.sh "/路径/VA-11 Hall-A Cyberpunk Bartender Action.app"`。

## 除 64 位化之外修复的问题

上游 Butterscotch 运行时需要的 VA-11 专属修复，均已包含在本包中：

- 按纹理 alpha 自动计算 GMS1.4 自动精灵包围盒（`bboxMode=0`）——修复设置菜单中按钮失灵。
- `FS_set_gm_save_area` / `FS_set_working_directory`（游戏 `_gmfilesystem_initialize` 调用）及 `%appdata%` 占位符映射——实现原版存档行为。
- 打包模式默认启用纹理懒加载，内存占用从约 1.3GB 降到约 540MB（与原版 runner 约 650MB 相当）。
- 修复 `last_call` 等含 Theora 视频流的内嵌 Ogg 曲目无法播放的问题。Runner 在内存中提取 Vorbis 音轨，不改动游戏文件。
- 通过 Valve 官方 Steamworks API 实现成就读取与解锁，并在每帧处理 Steam 回调。

## 已知限制

- 设置面板中扫描线开关的标签恒显示"Off"。这是游戏自身逻辑的 bug。
- Steam 云存档仅在 Mac 之间直接同步。发行商的 AutoCloud 配置将 Windows、macOS 与 Linux 存档放在不同命名空间，因此不能跨平台自动互通；如需转移，可从 Steam 云存档页面手动下载。

## 从源码构建

```sh
# Apple Silicon
make BACKEND=appkit -j4

# Intel 64 位（从 Apple Silicon 交叉编译）
make BACKEND=appkit CFLAGS="-arch x86_64" LDFLAGS="-arch x86_64" -j4
```

完整的 Butterscotch 构建文档见 [README.upstream.md](README.upstream.md)。

## 许可证与致谢

本项目是 [Butterscotch](https://github.com/ButterscotchRunner/Butterscotch) 的修改版本，依照其 [GNU Affero General Public License v3](LICENSES/Butterscotch-AGPL-3.0.txt) 发布。独立享有版权的原创文档文字采用 [MITNC-1.0](LICENSE)，不限制该运行时的 AGPL 授权。《VA-11 Hall-A》为 Sukeban Games 的作品；Steamworks 运行库由 Valve 提供。本项目是非官方兼容性工具，不分发任何游戏资源。
