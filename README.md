# Dotfiles & environment setup

Personal configuration for Bluefin DX, native Windows PowerShell 7 and Ubuntu on WSL 2. Each environment is independent; do not run the Bluefin bootstrap inside a container or WSL.

## Getting started

Install Git, configure an SSH key in GitHub and clone the private repository:

```bash
git clone git@github.com:oluizcarreira/dotfiles.git
cd dotfiles
```

Keep the checkout at a stable path because shell configuration files are linked to it. Never commit credentials, private keys or corporate settings.

## Bluefin DX

Run on the host:

```bash
bash bootstrap.sh
```

Requires Homebrew, Podman, Distrobox, Flatpak and Zsh. Installs CLI tools, Meslo fonts, Oh My Zsh, Powerlevel10k, mise, Kitty and the selected Flatpaks. Creates Ubuntu 26.04 dev-box and Rocky 9 davinci-box. Existing configuration files are backed up before linking. Native VS Code is expected from Bluefin DX.

Git configuration is local, not linked. If migrating an older symlink, close remote VS Code sessions and replace it with a local copy:
```bash
if test -L ~/.gitconfig; then
    cp -L ~/.gitconfig ~/.gitconfig.local
    mv -f ~/.gitconfig.local ~/.gitconfig
fi
```
Review generated credential helpers before committing.

## GNOME (optional)

Install the three user extensions listed in gnome/extensions.txt using Extension Manager, choosing versions compatible with your GNOME release. System extensions are supplied by Bluefin. Install WhiteSur icons (vinceliuice/WhiteSur-icon-theme) and Sweet-cursors from their trusted original distribution before restoring appearance. These downloads are intentionally manual until their sources and compatibility are verified.

```bash
bash gnome/restore.sh
```

Run in a GNOME session, not as root. The script backs up affected dconf settings, restores shortcuts, favorites, appearance and extension preferences, and enables/disables installed extensions. It does not install missing extensions. Configure Night Theme Switcher location locally. Review exports before committing; they may contain private or hardware-specific values.

## VS Code

Settings Sync remains the primary synchronization mechanism. Optional local snapshot application (close VS Code first; requires Python 3 and strict JSON, not JSONC):

```bash
python3 vscode/apply-settings.py bluefin ~/.config/Code/User/settings.json
bash vscode/install-extensions.sh
```

On Windows use PowerShell:
```powershell
python vscode/apply-settings.py windows "$env:APPDATA\Code\User\settings.json"
Get-Content vscode/extensions.txt | ForEach-Object { code --install-extension $_ }
Get-Content vscode/extensions-windows.txt | ForEach-Object { code --install-extension $_ }
```

Machine-specific settings are separated. Gemini project and corporate settings remain local. The merge preserves unrelated top-level keys but replaces managed keys.

For development start dev-box and use Dev Containers: Attach to Running Container with Podman. Set remoteUser to your Linux username. Use project virtual environments inside Ubuntu; shared mise runtimes may require compatible libraries.

## Windows

In PowerShell, subject to IT policies:
```powershell
.\windows\install-cli-windows.ps1
```

Installs CLI packages via WinGet, configures the PowerShell 7 profile, Oh My Posh, PSFzf and current-user Meslo fonts. Select MesloLGS NF in Windows Terminal. Reopen the terminal or sign out if needed. Git identity and runtime versions remain local. No automatic WSL or corporate software installation.

## Ubuntu WSL 2

After IT enables WSL, clone into the Linux home directory and run:
```bash
bash wsl/bootstrap.sh
```
Installs CLI tools, Zsh, plugins, Powerlevel10k, mise and uv. Use Windows Terminal and VS Code Remote - WSL. For 16 GB RAM, optionally start with 6 GB memory and 2 GB swap in .wslconfig; adjust for workloads and IT policy.

## NordVPN (optional)

Obtain the official release RPM from NordVPN and verify its origin. Run:
```bash
bash scripts/install-system.sh /path/to/nordvpn-release.rpm
```
Reboot when requested and rerun until nordvpn, nordvpn-gui, service and group are configured. Sign out and back in. The release RPM is deliberately not downloaded automatically; its current URL is unverified.

## DaVinci Resolve (optional)

```bash
bash scripts/setup-davinci.sh
distrobox enter davinci-box
```
Install the official Blackmagic .run installer inside Rocky. Export the desktop application with distrobox-export --app com.blackmagicdesign.resolve if that desktop entry exists. Verify NVIDIA acceleration and launch manually. The proprietary installer is not included.

## Maintenance and validation

- Update Bluefin using its normal update mechanism; update Flatpaks and Homebrew separately.
- Update Ubuntu with apt and Rocky with dnf inside their respective containers.
- Review changes before pulling: linked files may contain local edits.
- GitHub Actions checks Bash, PowerShell, Python and JSON syntax. Syntax checks do not prove successful installation.
- Test optional modules individually before relying on a fresh installation.

## Layout

- home/: shell, Git template, mise and Kitty configuration
- scripts/: Bluefin modules and optional NordVPN/Resolve setup
- gnome/: desktop snapshots and restore/export scripts
- vscode/: shared and platform settings, extension lists and helpers
- windows/: native PowerShell bootstrap and prompt
- wsl/: Ubuntu WSL bootstrap
- .github/workflows/: syntax validation

MIT — see LICENSE.
