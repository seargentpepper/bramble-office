#!/bin/sh
# Install (or update) Keydeck Desktop from the latest GitHub release, with menu shortcuts.
# Linux (x86_64): unpacked into ~/.local/share/keydeck (runs without FUSE), with launcher in ~/.local/bin.
# macOS: installed into ~/Applications.
set -eu

REPO=bramble-apps/bramble-office
URL="https://github.com/$REPO/releases/latest/download"
APPS="Keydeck"

say() { printf '%s\n' "$*"; }
fail() { say "Keydeck: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || fail "needs '$1' (install it and run this again)"; }

fetch() { # url file
    if command -v curl >/dev/null 2>&1; then curl -fL --progress-bar -o "$2" "$1"
    elif command -v wget >/dev/null 2>&1; then wget -q --show-progress -O "$2" "$1"
    else fail "needs curl or wget"; fi
}

uninstall=false
[ "${1:-}" = "--uninstall" ] && uninstall=true

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

case "$(uname -s)" in
Linux)
    [ "$(uname -m)" = x86_64 ] || fail "the Linux build is for x86_64 PCs only (this is $(uname -m))"
    data=${XDG_DATA_HOME:-$HOME/.local/share}
    dest=$data/keydeck
    bin=$HOME/.local/bin
    apps_dir=$data/applications
    icons=$data/icons/hicolor/256x256/apps
    if $uninstall; then
        rm -f "$bin/keydeck" "$apps_dir/bramble-keydeck.desktop" "$icons/bramble-keydeck.png"
        rm -rf "$dest"
        command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database -q "$apps_dir" || true
        say "Keydeck removed (your documents are untouched)."
        exit 0
    fi
    mkdir -p "$dest" "$bin" "$apps_dir" "$icons"
    say "Downloading Keydeck..."
    fetch "$URL/Keydeck-x86_64.AppImage" "$tmp/Keydeck.AppImage"
    chmod +x "$tmp/Keydeck.AppImage"
    (cd "$tmp" && "./Keydeck.AppImage" --appimage-extract >/dev/null 2>&1) || fail "couldn't unpack Keydeck"
    rm -rf "${dest:?}/keydeck"
    mv "$tmp/squashfs-root" "$dest/keydeck"
    rm -f "$tmp/Keydeck.AppImage"
    printf '#!/bin/sh\nexec "%s/AppRun" "$@"\n' "$dest/keydeck" > "$bin/keydeck"
    chmod +x "$bin/keydeck"
    png=$(ls "$dest/keydeck"/*.png 2>/dev/null | head -n 1)
    [ -n "$png" ] && cp "$png" "$icons/bramble-keydeck.png"
    src=$(ls "$dest/keydeck"/*.desktop | head -n 1)
    sed -e "s|^Exec=[^ ]*|Exec=\"$dest/keydeck/AppRun\"|" -e "s|^Icon=.*|Icon=bramble-keydeck|" -e '/^TryExec=/d' "$src" > "$apps_dir/bramble-keydeck.desktop"
    command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database -q "$apps_dir" || true
    command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$data/icons/hicolor" 2>/dev/null || true
    say "Keydeck is installed in your app menu."
    case ":$PATH:" in *":$bin:"*) ;; *) say "(To start it from a terminal too, add $bin to your PATH.)" ;; esac
    ;;
Darwin)
    dest=$HOME/Applications
    if $uninstall; then
        rm -rf "${dest:?}/Keydeck.app"
        say "Keydeck removed (your documents are untouched)."
        exit 0
    fi
    need unzip
    case "$(uname -m)" in arm64) zip=Keydeck-macos-apple-silicon.zip ;; *) zip=Keydeck-macos-intel.zip ;; esac
    say "Downloading Keydeck for macOS..."
    fetch "$URL/$zip" "$tmp/keydeck.zip"
    unzip -q "$tmp/keydeck.zip" -d "$tmp"
    mkdir -p "$dest"
    if [ -d "$tmp/keydeck/Keydeck.app" ]; then
        rm -rf "${dest:?}/Keydeck.app"
        mv "$tmp/keydeck/Keydeck.app" "$dest/"
        xattr -dr com.apple.quarantine "$dest/Keydeck.app" 2>/dev/null || true
        say "Keydeck is installed in $dest."
    fi
    ;;
*)
    fail "on Windows, run install.ps1 in PowerShell instead"
    ;;
esac
