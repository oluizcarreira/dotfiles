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
    # Pin the upstream revision; only install the cursor theme.
    git init -q "$tmp/Sweet"
    git -C "$tmp/Sweet" remote add origin https://github.com/EliverLara/Sweet.git
    git -C "$tmp/Sweet" fetch --depth 1 origin 75a5441dc6b982d8b7e60d290e94f9896b56b67b
    git -C "$tmp/Sweet" checkout -q --detach FETCH_HEAD
    source="$tmp/Sweet/kde/cursors/Sweet-cursors"
    test -f "$source/index.theme"
    test -d "$source/cursors"
    cp -a "$source" "$dest/"
fi
