#!/usr/bin/env bash
set -euo pipefail
[[ $EUID -ne 0 ]] || exit 1
dest="${XDG_DATA_HOME:-$HOME/.local/share}/icons"
mkdir -p "$dest"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
if [[ ! -f "$dest/WhiteSur-light/index.theme" ]]; then
    git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$tmp/WhiteSur"
    bash "$tmp/WhiteSur/install.sh" -d "$dest"
fi
if [[ ! -d "$HOME/.icons/Sweet-cursors/cursors" && ! -d "$dest/Sweet-cursors/cursors" ]]; then
    # KDE Store item 1393084; signed download URLs expire.
    if [[ $# -eq 0 ]]; then
        echo "Download Sweet-cursors.tar.xz from https://store.kde.org/p/1393084/"
        echo "Then rerun: bash gnome/install-themes.sh /path/to/Sweet-cursors.tar.xz"
        exit 1
    fi
    mkdir -p "$tmp/cursor"
    tar -xJf "$1" -C "$tmp/cursor" --no-same-owner --no-same-permissions
    test -f "$tmp/cursor/Sweet-cursors/index.theme"
    test -d "$tmp/cursor/Sweet-cursors/cursors"
    cp -a "$tmp/cursor/Sweet-cursors" "$dest/"
fi
