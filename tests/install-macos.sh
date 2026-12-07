#!/bin/bash
# Exercise real macOS signing and a byte-level restoration of synthetic app bundles.
# Usage: bash tests/install-macos.sh SCRIPTS_DIR PAYLOAD_DIR [case ...]
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin

[ "$(/usr/bin/uname -s)" = Darwin ] || { echo 'macOS is required' >&2; exit 2; }
if [ "$#" -lt 2 ]; then
    echo "usage: $0 SCRIPTS_DIR PAYLOAD_DIR [vdf|fresh|fresh-unsigned|upgrade|rollback-signed|rollback-unsigned|legacy|legacy-upgrade|damaged|missing-payload ...]" >&2
    exit 2
fi
SCRIPTS_DIR="$(cd "$1" && pwd -P)"
PAYLOAD_DIR="$(cd "$2" && pwd -P)"
shift 2
if [ "$#" -eq 0 ]; then
    set -- vdf fresh fresh-unsigned upgrade rollback-signed rollback-unsigned legacy legacy-upgrade damaged missing-payload
fi
WORK="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/va11-regression.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
APP_NAME='VA-11 Hall-A Cyberpunk Bartender Action.app'
PKG="$WORK/package with spaces"
mkdir "$PKG"
cp "$SCRIPTS_DIR/install.sh" "$SCRIPTS_DIR/uninstall.sh" "$PKG/"
cp "$PAYLOAD_DIR/butterscotch" "$PAYLOAD_DIR/libsteam_api.dylib" "$PKG/"
chmod +x "$PKG/install.sh" "$PKG/uninstall.sh" "$PKG/butterscotch"

fail() { printf 'FAIL [%s] %s\n' "$CASE" "$*" >&2; exit 1; }
new_case() {
    CASE="$1"
    FIXTURE="$WORK/case-$CASE"
    FAKE_HOME="$FIXTURE/fake home"
    FAKE_STEAM="$FAKE_HOME/Library/Application Support/Steam"
    CLOUD="$FAKE_HOME/Library/Application Support/VA_11_Hall_A/saves"
    EXTERNAL="$FIXTURE/external library"
    APP="$FAKE_STEAM/steamapps/common/VA-11 HALL-A/$APP_NAME"
    LOG="$FIXTURE/script.log"
    mkdir -p "$CLOUD"
    export VA11_TARGET_HOME="$FAKE_HOME" VA11_LANGUAGE=en
}

make_app() {
    local signature="$1" steam_api="$2"
    mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/saves"
    cat >"$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.va11.installer-regression</string>
<key>CFBundleName</key><string>VA11 Test</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleExecutable</key><string>Mac_Runner</string>
</dict></plist>
PLIST
    printf 'mark as fixture game contents\n' >"$APP/Contents/Resources/game.ios"
    printf 'bundled older save\n' >"$APP/Contents/Resources/saves/existing.sav"
    printf 'bundled new save\n' >"$APP/Contents/Resources/saves/new.sav"
    printf 'current external save\n' >"$CLOUD/existing.sav"
    cp /usr/bin/true "$APP/Contents/MacOS/Mac_Runner"
    if [ "$steam_api" = present ]; then
        cp "$PKG/libsteam_api.dylib" "$APP/Contents/MacOS/libsteam_api.dylib"
    fi
    if [ "$signature" = signed ]; then
        /usr/bin/codesign --force --deep --sign - "$APP" >/dev/null 2>&1
        /usr/bin/codesign --verify --deep --strict "$APP"
    fi
}

run_script() {
    local script="$1"
    shift
    if ! "$PKG/$script" "$@" >"$LOG" 2>&1; then
        cat "$LOG" >&2
        fail "$script returned nonzero"
    fi
}
entry_point() {
    /usr/libexec/PlistBuddy -c 'Print CFBundleExecutable' "$APP/Contents/Info.plist"
}
snapshot() {
    (cd "$APP" && find . -type f -exec /usr/bin/shasum -a 256 {} + | LC_ALL=C sort)
}
expect_snapshot() {
    local baseline="$1"
    snapshot >"$FIXTURE/after"
    /usr/bin/diff -u "$baseline" "$FIXTURE/after" || fail 'app file tree differs from preoperation state'
}
expect_install() {
    [ "$(entry_point)" = butterscotch ] || fail 'wrong installed entry point'
    [ -x "$APP/Contents/MacOS/butterscotch" ] || fail 'runner is missing'
    [ -f "$APP/Contents/MacOS/libsteam_api.dylib" ] || fail 'Steamworks runtime is missing'
    [ "$(cat "$APP/Contents/Resources/game.ios")" = 'mark as fixture game contents' ] || fail 'game data changed'
    /usr/bin/codesign --verify --deep --strict "$APP" || fail 'installed signature is invalid'
    expect_saves
}
expect_saves() {
    [ "$(cat "$CLOUD/existing.sav")" = 'current external save' ] || fail 'existing save was overwritten'
    [ -f "$CLOUD/new.sav" ] || fail 'missing save was not migrated or was lost'
    [ "$(cat "$CLOUD/new.sav")" = 'bundled new save' ] || fail 'missing save content is incorrect'
}
legacy_install_fixture() {
    cp "$APP/Contents/Info.plist" "$APP/Contents/Info.plist.va11-orig"
    cp "$PKG/butterscotch" "$APP/Contents/MacOS/butterscotch"
    /usr/libexec/PlistBuddy -c 'Set CFBundleExecutable butterscotch' "$APP/Contents/Info.plist"
    # v1 legacy install signed the outer app but did not require a strict check.
    /usr/bin/codesign --force --deep --sign - "$APP" >/dev/null 2>&1
}

for case_name; do
    (
        new_case "$case_name"
        case "$CASE" in
            vdf)
                APP="$EXTERNAL/steamapps/common/VA-11 HALL-A/$APP_NAME"
                make_app signed absent
                # New-format VDF in the Steam steamapps folder, without the legacy config copy.
                mkdir -p "$FAKE_STEAM/steamapps"
                cat >"$FAKE_STEAM/steamapps/libraryfolders.vdf" <<VDF
"libraryfolders"
{
    "0"
    {
        "path" "$FAKE_STEAM"
        "apps" {}
    }
    "1"
    {
        "path" "$EXTERNAL"
        "apps"
        {
            "447530" "240817249"
        }
    }
}
VDF
                snapshot >"$FIXTURE/before"
                run_script install.sh
                expect_install
                run_script uninstall.sh
                expect_snapshot "$FIXTURE/before"
                expect_saves
                ;;
            fresh|fresh-unsigned|upgrade)
                with_steam_api=absent
                if [ "$CASE" = upgrade ]; then with_steam_api=present; fi
                signature=signed
                if [ "$CASE" = fresh-unsigned ]; then signature=unsigned; fi
                make_app "$signature" "$with_steam_api"
                snapshot >"$FIXTURE/before"
                if [ "$CASE" != upgrade ]; then
                    run_script install.sh
                else
                    run_script install.sh "$APP/"
                    expect_install
                    # The second install must not replace the backup with patched state.
                    run_script install.sh "$APP/"
                fi
                expect_install
                run_script uninstall.sh "$APP"
                [ "$(entry_point)" = Mac_Runner ] || fail 'wrong restored entry point'
                if [ "$signature" = signed ]; then
                    /usr/bin/codesign --verify --deep --strict "$APP" || fail 'restored signature is invalid'
                fi
                expect_snapshot "$FIXTURE/before"
                expect_saves
                ;;
            rollback-signed|rollback-unsigned)
                signature="${CASE#rollback-}"
                make_app "$signature" absent
                snapshot >"$FIXTURE/before"
                mkdir "$FIXTURE/bin"
                cat >"$FIXTURE/bin/codesign" <<'MOCK'
#!/bin/bash
/usr/bin/codesign "$@" || exit $?
if [[ " $* " == *" --sign "* && "${*: -1}" = *.app ]]; then
    touch "$ROLLBACK_MARKER"
    exit 38
fi
MOCK
                chmod +x "$FIXTURE/bin/codesign"
                if PATH="$FIXTURE/bin:$PATH" ROLLBACK_MARKER="$FIXTURE/triggered" "$PKG/install.sh" "$APP" >"$LOG" 2>&1; then
                    cat "$LOG" >&2
                    fail 'installer succeeded despite injected signing failure'
                fi
                [ -f "$FIXTURE/triggered" ] || { cat "$LOG" >&2; fail 'did not reach injected post-signing failure'; }
                expect_snapshot "$FIXTURE/before"
                if [ "$signature" = signed ]; then /usr/bin/codesign --verify --deep --strict "$APP"; fi
                [ ! -e "$CLOUD/new.sav" ] || fail 'failed install migrated saves'
                [ "$(cat "$CLOUD/existing.sav")" = 'current external save' ] || fail 'failed install modified an existing save'
                ;;
            legacy|legacy-upgrade)
                make_app signed present
                legacy_install_fixture
                if [ "$CASE" = legacy-upgrade ]; then
                    run_script install.sh "$APP"
                    expect_install
                    [ -f "$APP.va11-64bit-backup/Info.plist" ] || fail 'legacy backup not migrated'
                fi
                run_script uninstall.sh "$APP"
                [ "$(entry_point)" = Mac_Runner ] || fail 'legacy entry point not restored'
                [ ! -e "$APP/Contents/MacOS/butterscotch" ] || fail 'patch runner remains'
                [ ! -e "$APP/Contents/Info.plist.va11-orig" ] || fail 'legacy backup remains inside the restored app'
                /usr/bin/codesign --verify --deep --strict "$APP" || fail 'legacy-restored signature is invalid'
                [ "$(cat "$CLOUD/existing.sav")" = 'current external save' ] || fail 'uninstall modified an existing save'
                ;;
            damaged)
                make_app signed absent
                /usr/libexec/PlistBuddy -c 'Set CFBundleExecutable butterscotch' "$APP/Contents/Info.plist"
                cp "$PKG/butterscotch" "$APP/Contents/MacOS/butterscotch"
                snapshot >"$FIXTURE/before"
                if "$PKG/install.sh" "$APP" >"$LOG" 2>&1; then
                    fail 'installer accepted a patched bundle without original backup'
                fi
                expect_snapshot "$FIXTURE/before"
                ;;
            missing-payload)
                make_app signed absent
                snapshot >"$FIXTURE/before"
                mkdir "$FIXTURE/package without payload"
                cp "$PKG/install.sh" "$FIXTURE/package without payload/"
                if "$FIXTURE/package without payload/install.sh" "$APP" >"$LOG" 2>&1; then
                    fail 'installer accepted a missing payload'
                fi
                expect_snapshot "$FIXTURE/before"
                ;;
            *) fail 'unknown case' ;;
        esac
        printf 'PASS %s\n' "$CASE"
    )
done
