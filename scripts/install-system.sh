#!/bin/bash
set -euo pipefail
# Run on Bluefin only. Supply the official NordVPN release RPM path.
command -v rpm-ostree >/dev/null
if ! rpm -q nordvpn-release >/dev/null; then
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    rpmfile="${1:-$tmp/nordvpn-release.rpm}"
    if [[ $# -eq 0 ]]; then
        curl -fL --proto '=https' https://repo.nordvpn.com/yum/nordvpn/centos/noarch/Packages/n/nordvpn-release-1.0.0-1.noarch.rpm -o "$rpmfile"
    fi
    [[ "$(rpm -qp --qf '%{NAME}' "$rpmfile")" == nordvpn-release ]]
    sudo rpm-ostree install "$rpmfile"
    echo "Reboot, then run this script again."
    exit 0
fi
if ! rpm -q nordvpn nordvpn-gui >/dev/null; then
    sudo rpm-ostree install --idempotent nordvpn nordvpn-gui
    echo "Reboot, then run this script again."
    exit 0
fi
sudo systemctl enable --now nordvpnd
sudo usermod -aG nordvpn "$(id -un)"
echo "Log out and back in before using NordVPN."
