#!/usr/bin/env bash
set -e

echo "=== Configurando ambiente CLI no Ubuntu (WSL) ==="

# 1. Atualizar repositórios e instalar utilitários base via APT
echo "--> Instalando dependências essenciais via APT..."
sudo apt update && sudo apt install -y \
    curl \
    git \
    zsh \
    build-essential \
    fzf \
    ripgrep \
    bat \
    fd-find \
    unzip \
    jq

# Compatibilidade de comandos bat e fd no Ubuntu
mkdir -p "$HOME/.local/bin"
[ ! -f "$HOME/.local/bin/bat" ] && ln -sf /usr/bin/batcat "$HOME/.local/bin/bat"
[ ! -f "$HOME/.local/bin/fd" ] && ln -sf /usr/bin/fdfind "$HOME/.local/bin/fd"

# 2. Instalação do mise
echo "--> Verificando mise..."
if ! command -v mise &> /dev/null; then
    curl -fsSL https://mise.jdx.dev/install.sh | sh
fi

# 3. Instalação do Oh My Zsh
echo "--> Configurando Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# 4. Tema Powerlevel10k e Plugins
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

echo "--> Baixando tema Powerlevel10k..."
if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
fi

echo "--> Baixando plugins..."
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# 5. Criar links simbólicos a partir da pasta home/
echo "--> Vinculando dotfiles..."
ln -sf "$HOME/dotfiles/home/.zshrc" "$HOME/.zshrc"
ln -sf "$HOME/dotfiles/home/.p10k.zsh" "$HOME/.p10k.zsh"
[ -f "$HOME/dotfiles/home/.gitconfig" ] && ln -sf "$HOME/dotfiles/home/.gitconfig" "$HOME/.gitconfig"

# 6. Definir o Zsh como shell padrão
if [ "$SHELL" != "$(which zsh)" ]; then
    echo "--> Definindo Zsh como shell padrão..."
    sudo chsh -s "$(which zsh)" "$USER"
fi

echo "=== Configuração concluída com sucesso! ==="
