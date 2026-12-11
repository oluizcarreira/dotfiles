#!/bin/bash
set -euo pipefail
flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
APPS=(
com.bitwarden.desktop
com.discordapp.Discord
com.getpostman.Postman
com.github.tchx84.Flatseal
com.google.Chrome
com.mattjakeman.ExtensionManager
com.obsproject.Studio
com.rtosta.zapzap
com.valvesoftware.Steam
io.dbeaver.DBeaverCommunity
io.github.flattool.Warehouse
io.github.getnf.embellish
io.github.kolunmi.Bazaar
io.missioncenter.MissionCenter
io.mrarm.mcpelauncher
io.podman_desktop.PodmanDesktop
me.iepure.devtoolbox
org.deskflow.deskflow
org.fedoraproject.MediaWriter
org.fkoehler.KTailctl
org.freedesktop.Piper
org.gnome.DejaDup
org.gnome.Firmware
org.gnome.Loupe
org.gnome.TextEditor
org.localsend.localsend_app
org.mozilla.firefox
org.mozilla.thunderbird
org.onlyoffice.desktopeditors
org.prismlauncher.PrismLauncher
org.videolan.VLC
)
flatpak install --system -y --noninteractive flathub "${APPS[@]}"
