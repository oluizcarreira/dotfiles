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
    echo "Sweet-cursors source not verified; install using Embellish or copy your existing theme."
fi
