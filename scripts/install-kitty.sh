#!/usr/bin/env bash
set -euo pipefail
if ! command -v kitty >/dev/null && [[ ! -x "$HOME/.local/kitty.app/bin/kitty" ]]; then
    curl -fsSL https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin
fi
app="$HOME/.local/kitty.app"
if [[ -x "$app/bin/kitty" ]]; then
    mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"
    for bin in kitty kitten; do
        if [[ -x "$app/bin/$bin" && ! -e "$HOME/.local/bin/$bin" && ! -L "$HOME/.local/bin/$bin" ]]; then
            ln -s "$app/bin/$bin" "$HOME/.local/bin/$bin"
        fi
    done
    for desktop in kitty.desktop kitty-open.desktop; do
        if [[ -f "$app/share/applications/$desktop" && ! -e "$HOME/.local/share/applications/$desktop" ]]; then
            sed -e "s|^Exec=kitty|Exec=$app/bin/kitty|" -e "s|^Icon=kitty|Icon=$app/share/icons/hicolor/256x256/apps/kitty.png|" "$app/share/applications/$desktop" > "$HOME/.local/share/applications/$desktop"
        fi
    done
fi
