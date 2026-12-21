#!/bin/bash
# Package a prebuilt, signed Universal runner. No compilation takes place here.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PACKAGE="VA-11-Hall-A-64bit-universal"
RUNNER="${1:?Usage: build-zip.sh /path/to/prebuilt-universal-runner [output-dir]}"
OUT="${2:-$ROOT/dist-bin}"
STEAM_API="$ROOT/vendor/steamworks/redistributable_bin/osx/libsteam_api.dylib"

for binary in "$RUNNER" "$STEAM_API"; do
    archs=" $(lipo -archs "$binary") "
    if [[ "$archs" != *" arm64 "* || "$archs" != *" x86_64 "* ]]; then
        echo "Missing required architectures in $binary: $archs" >&2
        exit 1
    fi
done
for arch in arm64 x86_64; do
    minos="$(otool -arch "$arch" -l "$RUNNER" | awk '/cmd LC_BUILD_VERSION/{found=1; next} found && $1=="minos"{print $2; found=0}')"
    [ "$minos" = "11.0" ] || { echo "Unexpected $arch deployment target: $minos" >&2; exit 1; }
    symbols="$(nm -arch "$arch" -gU "$STEAM_API")"
    for symbol in SteamAPI_InitFlat SteamAPI_RunCallbacks SteamAPI_SteamUserStats_v013 SteamAPI_ISteamUserStats_SetAchievement SteamAPI_ISteamUserStats_StoreStats; do
        grep " _${symbol}$" >/dev/null <<< "$symbols"
    done
done
codesign --verify --strict --all-architectures "$RUNNER"

stage="$(mktemp -d "${TMPDIR:-/tmp}/va11-zip.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
mkdir -p "$OUT" "$stage/$PACKAGE"
export COPYFILE_DISABLE=1
install -m 755 "$RUNNER" "$stage/$PACKAGE/butterscotch"
install -m 755 "$STEAM_API" "$stage/$PACKAGE/libsteam_api.dylib"
for script in install.sh uninstall.sh 'Install VA-11 Hall-A 64bit.command'; do
    install -m 755 "$ROOT/$script" "$stage/$PACKAGE/$script"
done
mkdir -p "$stage/$PACKAGE/LICENSES"
install -m 644 "$ROOT/LICENSES/Butterscotch-AGPL-3.0.txt" "$stage/$PACKAGE/LICENSES/Butterscotch-AGPL-3.0.txt"
for doc in LICENSE RELEASE_NOTES.md README.md README.zh-CN.md; do
    install -m 644 "$ROOT/$doc" "$stage/$PACKAGE/$doc"
done
xattr -cr "$stage/$PACKAGE"
(cd "$stage" && zip -X -q -r "$PACKAGE.zip" "$PACKAGE")
unzip -tq "$stage/$PACKAGE.zip"
(cd "$stage" && shasum -a 256 "$PACKAGE.zip" > "$PACKAGE.zip.sha256")
install -m 644 "$stage/$PACKAGE.zip" "$stage/$PACKAGE.zip.sha256" "$OUT/"
install -m 755 "$ROOT/install-online.sh" "$ROOT/uninstall.sh" "$OUT/"
