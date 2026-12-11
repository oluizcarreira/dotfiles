#!/usr/bin/env bash
set -euo pipefail
podman container exists davinci-box || { echo "Create davinci-box with scripts/setup-distrobox.sh first"; exit 1; }
distrobox enter davinci-box -- sudo dnf install -y alsa-lib apr apr-util bc binutils fontconfig freetype fuse-libs libXScrnSaver libXcursor libXfixes libXi libXinerama libXrandr libXrender libXtst libglvnd-egl libglvnd-opengl libusbx libxcrypt-compat libxkbcommon libxkbcommon-x11 mesa-libGLU mtdev ocl-icd pulseaudio-libs xcb-util xcb-util-cursor xcb-util-image xcb-util-keysyms xcb-util-renderutil xcb-util-wm xorg-x11-xauth
echo "Install DaVinci Resolve using the official Blackmagic installer inside davinci-box."
echo "After installation, run distrobox-export --app com.blackmagicdesign.resolve inside the container if the desktop entry exists."
