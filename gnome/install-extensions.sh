#!/usr/bin/env bash
set -euo pipefail
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
version="$(gnome-shell --version | awk '{print $3}')"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
while IFS= read -r uuid; do
    [[ -n "$uuid" ]] || continue
    if gnome-extensions list | grep -Fxq "$uuid"; then continue; fi
    url="$(curl -fsSG https://extensions.gnome.org/extension-info/ --data-urlencode "uuid=$uuid" --data-urlencode "shell_version=$version" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("download_url") or "")')"
    [[ "$url" == /download-extension/* ]] || { echo "No compatible download for $uuid"; exit 1; }
    curl -fsSL "https://extensions.gnome.org$url" -o "$tmp/extension.zip"
    python3 -c 'import json,sys,zipfile; m=json.loads(zipfile.ZipFile(sys.argv[1]).read("metadata.json")); assert m["uuid"]==sys.argv[2]; assert any(v.split(".")[0]==sys.argv[3].split(".")[0] for v in m["shell-version"])' "$tmp/extension.zip" "$uuid" "$version"
    gnome-extensions install "$tmp/extension.zip"
done < "$dir/extensions.txt"
echo "Log out and back in before running restore.sh."
