#!/usr/bin/env bash
set -euo pipefail
grep -qi microsoft /proc/sys/kernel/osrelease || { echo "Run inside WSL Ubuntu"; exit 1; }
. /etc/os-release
[[ "$ID" == ubuntu ]] || { echo "Ubuntu required"; exit 1; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sudo apt-get update
sudo apt-get install -y zsh git curl wget ca-certificates build-essential pkg-config libssl-dev libpq-dev python3-dev eza bat sqlite3 fzf ripgrep fd-find jq
export PATH="$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.local/bin"
if ! command -v mise >/dev/null; then curl -fsSL https://mise.run | sh; fi
if ! command -v uv >/dev/null; then curl -LsSf https://astral.sh/uv/install.sh | sh; fi
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    git clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
fi
custom="$HOME/.oh-my-zsh/custom"
clone() { [[ -d "$2" ]] || git clone --depth 1 "$1" "$2"; }
clone https://github.com/zsh-users/zsh-autosuggestions "$custom/plugins/zsh-autosuggestions"
clone https://github.com/zsh-users/zsh-syntax-highlighting "$custom/plugins/zsh-syntax-highlighting"
clone https://github.com/larkery/zsh-histdb "$custom/plugins/zsh-histdb"
clone https://github.com/romkatv/powerlevel10k "$custom/themes/powerlevel10k"
for file in .zshrc .p10k.zsh; do
    src="$ROOT/home/$file"; dst="$HOME/$file"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then continue; fi
    if [[ -e "$dst" || -L "$dst" ]]; then mv "$dst" "$dst.bak.$(date +%s%N)"; fi
    ln -s "$src" "$dst"
done
sudo chsh -s "$(command -v zsh)" "$(id -un)"
echo "Select Python per project with mise; reopen WSL. Git identity is unchanged."
