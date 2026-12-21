# VA-11 Hall-A 64-bit Runner for macOS

[![macOS builds](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/actions/workflows/build-macos.yml/badge.svg)](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/actions/workflows/build-macos.yml)

<p align="center">
  <a href="README.md">English</a> |
  <a href="README.zh-CN.md">简体中文</a>
</p>

A native 64-bit runner for the macOS Steam release of *VA-11 Hall-A: Cyberpunk Bartender Action*, built on the open-source GameMaker Studio 1.4 runner [Butterscotch](https://github.com/ButterscotchRunner/Butterscotch). It replaces the game's original 32-bit `Mac_Runner`, which cannot launch on macOS 10.15 Catalina or later.

Current reference test: Apple Silicon Mac running macOS 27.0, Steam release of VA-11 Hall-A (AppID 447530, `game.ios` bytecode v15). Boot, bartending, the settings panel (volume / scanlines / fullscreen), and save files are covered by local testing.

<p align="center">
  <img src="docs/images/apple-silicon-native.png" alt="VA-11 Hall-A running natively on Apple Silicon, shown as an Apple process in Activity Monitor" width="900">
  <br>
  <em>Native Apple Silicon (arm64) support — Activity Monitor identifies the running game as an Apple process.</em>
</p>

> **Note:** The installer contains fixes only. You must own VA-11 Hall-A on Steam; this repository does not include or distribute the game.

## Requirements

- macOS 11 or later on Apple Silicon (arm64) or 64-bit Intel (x86_64)
- VA-11 Hall-A installed via Steam (default location: `~/Library/Application Support/Steam/steamapps/common/VA-11 HALL-A/`)

## Install with curl (recommended)

Install the game from Steam and quit it if it is running. Paste this line into Terminal:

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/install-online.sh' -o "$d/install-online.sh"; /bin/bash "$d/install-online.sh")
```

The script downloads a versioned Release ZIP, checks its SHA-256, and installs the native Universal runner and Valve's Steamworks library. It finds the game in your Steam libraries and keeps a backup beside the app. No Xcode command-line tools are required. When it finishes, launch the game from Steam.

### Manual install

Download `VA-11-Hall-A-64bit-universal.zip` from [GitHub Releases](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases). Extract it, open Terminal in the extracted folder, and run:

```sh
bash ./install.sh
```

You can also double-click `Install VA-11 Hall-A 64bit.command`. If the game was not found, pass its app path to the script:

```sh
bash ./install.sh "/path/to/VA-11 Hall-A Cyberpunk Bartender Action.app"
```

For install errors, copy the Terminal output when opening a [GitHub issue](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/issues). The installer signs the app locally. If macOS blocks the first launch, use **System Settings → Privacy & Security → Open Anyway** for this app.

## Saves and Steam Cloud

Save files remain compatible with the original game and are written to `~/Library/Application Support/VA_11_Hall_A/saves/`. The installer only migrates old saves that are missing from that destination, so existing progress is never overwritten. When the game is launched through Steam, the publisher's AutoCloud configuration handles uploads and downloads.

## Uninstall with curl (recommended)

Quit the game, then paste this line into Terminal:

```sh
(set -e; d="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-bootstrap.XXXXXX")"; trap '/bin/rm -rf "$d"' EXIT; /usr/bin/curl -fsSL --retry 2 --proto '=https' --proto-redir '=https' 'https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/uninstall.sh' -o "$d/uninstall.sh"; /bin/bash "$d/uninstall.sh")
```

This downloads only the standalone uninstaller. The script restores the original runner from the backup and leaves your saves alone. If a legacy backup lacks the original signature, the script signs the restored app ad hoc. The original 32-bit runner cannot play on modern macOS.

### Manual uninstall

Run `bash ./uninstall.sh` from the extracted ZIP, or download the standalone [`uninstall.sh`](https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/v1.1.1/uninstall.sh) and run:

```sh
bash ~/Downloads/uninstall.sh
```

If Steam library detection misses the game, pass the app path in quotes, for example `bash ./uninstall.sh "/path/to/VA-11 Hall-A Cyberpunk Bartender Action.app"` from the extracted ZIP.

## What was fixed beyond 64-bit

The upstream Butterscotch runtime needed VA-11-specific fixes, all included in this package:

- GMS1.4 automatic sprite bounding boxes (`bboxMode=0`) computed from texture alpha — fixes broken menu hitboxes (volume buttons, sliders) and click crosstalk.
- `FS_set_gm_save_area` / `FS_set_working_directory` (used by the game's `_gmfilesystem_initialize`) with `%appdata%` placeholder mapping — enables the save behavior described above.
- Lazy texture loading by default in bundled mode, cutting the GPU memory footprint from ~1.3GB to ~540MB (comparable to the original runner's ~650MB).
- Embedded Ogg tracks such as `last_call` now play even when they also contain a Theora video stream. The runner extracts the Vorbis audio in memory without changing the game files.
- Achievement reads and unlocks through Valve's official Steamworks API, with Steam callbacks processed every frame.

## Known limitations

- The scanlines toggle label in the settings panel always displays "Off". This is a bug in the game's own logic.
- Steam Cloud syncs directly between Macs only. The publisher's AutoCloud configuration places Windows, macOS, and Linux saves in separate namespaces, so they do not sync across platforms automatically. Use Steam's cloud-file page for manual transfer when needed.

## Building from source

```sh
# Apple Silicon
make BACKEND=appkit -j4

# Intel 64-bit (cross-compile from Apple Silicon)
make BACKEND=appkit CFLAGS="-arch x86_64" LDFLAGS="-arch x86_64" -j4
```

See [README.upstream.md](README.upstream.md) for the full Butterscotch build documentation.

## License and credits

This project is a modified build of [Butterscotch](https://github.com/ButterscotchRunner/Butterscotch), licensed under the [GNU Affero General Public License v3](LICENSES/Butterscotch-AGPL-3.0.txt), which governs the modified runtime. Independently owned original documentation prose is under [MITNC-1.0](LICENSE); the separate grant does not restrict the runtime. *VA-11 Hall-A* is a game by Sukeban Games; the Steamworks runtime is provided by Valve. This is an unofficial compatibility tool and distributes no game assets.
