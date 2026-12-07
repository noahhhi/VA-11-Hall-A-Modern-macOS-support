#!/bin/bash
# Download and verify the portable release before running its installer.
set -euo pipefail

VERSION="v1.1.0"
RELEASE_URL="https://github.com/noahhhi/VA-11-Hall-A-Modern-macOS-support/releases/download/$VERSION"
PACKAGE="VA-11-Hall-A-64bit-universal"

fail() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

if [ "${1:-}" = "--help" ]; then
    printf 'Usage: bash install-online.sh ["/path/to/VA-11 Hall-A Cyberpunk Bartender Action.app"]\n'
    exit 0
fi
[ "$#" -le 1 ] || fail "expected at most one game app path"
[ "$(/usr/bin/uname -s)" = "Darwin" ] || fail "macOS 11 or newer is required"
macos="$(/usr/bin/sw_vers -productVersion)"
[ "${macos%%.*}" -ge 11 ] || fail "macOS 11 or newer is required (found $macos)"

stage="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-online.XXXXXX")"
trap '/bin/rm -rf "$stage"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

download() {
    /usr/bin/curl --fail --silent --show-error --location --retry 2 \
        --proto '=https' --proto-redir '=https' --output "$stage/$1" "$RELEASE_URL/$1"
}

download "$PACKAGE.zip"
download "$PACKAGE.zip.sha256"
expected="$(/usr/bin/awk 'NR == 1 { print $1 }' "$stage/$PACKAGE.zip.sha256")"
[[ "$expected" =~ ^[0-9a-f]{64}$ ]] || fail "invalid SHA-256 checksum from GitHub Releases"
actual="$(/usr/bin/shasum -a 256 < "$stage/$PACKAGE.zip")"
[ "${actual%% *}" = "$expected" ] || fail "downloaded ZIP failed SHA-256 verification"

/usr/bin/unzip -q "$stage/$PACKAGE.zip" -d "$stage"
/bin/bash "$stage/$PACKAGE/install.sh" "$@"
