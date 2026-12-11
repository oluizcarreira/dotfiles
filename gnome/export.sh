#!/usr/bin/env bash
set -euo pipefail
out="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for path in org/gnome/desktop/wm/keybindings org/gnome/settings-daemon/plugins/media-keys org/gnome/mutter/keybindings org/gnome/shell/keybindings; do
    dconf dump "/$path/" > "$out/${path//\//-}.ini"
done
gnome-extensions list --user > "$out/extensions.txt"
gnome-extensions list --enabled > "$out/extensions-enabled.txt"
gsettings get org.gnome.shell favorite-apps > "$out/favorite-apps.txt"
echo "Review exported files for private paths or custom commands before committing."
