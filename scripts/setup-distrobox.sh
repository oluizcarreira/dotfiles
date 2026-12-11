#!/bin/bash
set -euo pipefail

if ! podman container exists dev-box; then
    distrobox create --image docker.io/library/ubuntu:26.04 --name dev-box --yes
fi
distrobox enter dev-box -- bash -c 'sudo env TERM=xterm-256color DEBIAN_FRONTEND=noninteractive apt-get update && sudo env TERM=xterm-256color DEBIAN_FRONTEND=noninteractive apt-get install -y build-essential curl git pkg-config libssl-dev libpq-dev python3-dev zsh eza bat sqlite3 kitty-terminfo'
distrobox enter dev-box -- bash -c 'sudo chsh -s /usr/bin/zsh "$(id -un)"'

if ! podman container exists davinci-box; then
    distrobox create --image quay.io/rockylinux/rockylinux:9 --name davinci-box --nvidia --yes
fi
