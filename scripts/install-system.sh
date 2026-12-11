#!/bin/bash
set -euo pipefail
# Run on Bluefin only. Supply the official NordVPN release RPM path.
command -v rpm-ostree >/dev/null
if ! rpm -q nordvpn-release >/dev/null; then
    : "${1:?Supply the official NordVPN release RPM path}"
    sudo rpm-ostree install "$1"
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
