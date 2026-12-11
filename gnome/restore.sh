#!/usr/bin/env bash
set -euo pipefail
[[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]] || { echo "Run in a GNOME desktop session"; exit 1; }
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup="$HOME/.local/state/dotfiles/gnome-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup"
load() {
    dconf dump "$1" > "$backup/$2"
    dconf load "$1" < "$dir/$2"
}
load /org/gnome/desktop/interface/ interface.ini
load /org/gnome/desktop/wm/preferences/ wm-preferences.ini
load /org/gnome/shell/extensions/ extensions.ini
load /org/gnome/settings-daemon/plugins/media-keys/ org-gnome-settings-daemon-plugins-media-keys.ini
load /org/gnome/shell/keybindings/ org-gnome-shell-keybindings.ini
gsettings get org.gnome.shell favorite-apps > "$backup/favorite-apps.txt"
gsettings set org.gnome.shell favorite-apps "$(cat "$dir/favorite-apps.txt")"
gnome-extensions list --enabled > "$backup/extensions-enabled.txt"
while IFS= read -r uuid; do
    if gnome-extensions info "$uuid" >/dev/null 2>&1; then
        gnome-extensions enable "$uuid" || echo "Could not enable $uuid"
    else
        echo "Install compatible extension first: $uuid"
    fi
done < "$dir/extensions-enabled.txt"
while IFS= read -r uuid; do
    if gnome-extensions info "$uuid" >/dev/null 2>&1; then
        gnome-extensions disable "$uuid" || echo "Could not disable $uuid"
    fi
done < "$dir/extensions-disabled.txt"
echo "Backups: $backup. Check themes and extension compatibility; log out and back in if necessary."
