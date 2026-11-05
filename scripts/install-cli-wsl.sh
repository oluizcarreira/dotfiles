#!/usr/bin/env bash
set -e

echo "=== Configurando ambiente CLI completo no Ubuntu (WSL) ==="

# 1. Configurar repositório oficial do eza
echo "--> Configurando repositório do eza..."
sudo apt update && sudo apt install -y gpg wget curl ca-certificates
sudo install -m 0755 -d /etc/apt/keyrings
if [ ! -f /etc/apt/keyrings/gierens.gpg ]; then
    wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/gierens.gpg
    echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" | sudo tee /etc/apt/sources.list.d/gierens.list
    sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
fi

# 2. Instalar utilitários, sqlite3 (para o histdb), eza e libs de compilação do Python
echo "--> Instalando dependências essenciais e compiladores..."
sudo apt update && sudo apt install -y \
    git \
    zsh \
    build-essential \
    fzf \
    ripgrep \
    bat \
    fd-find \
    unzip \
    jq \
    eza \
    sqlite3 \
    libsqlite3-dev \
    libssl-dev \
    zlib1g-dev \
    libbz2-dev \
    libreadline-dev \
    libncursesw5-dev \
    xz-utils \
    tk-dev \
    libxml2-dev \
    libxmlsec1-dev \
    libffi-dev \
    liblzma-dev

# 3. Links de compatibilidade bat e fd no Ubuntu
mkdir -p "$HOME/.local/bin"
[ ! -f "$HOME/.local/bin/bat" ] && ln -sf /usr/bin/batcat "$HOME/.local/bin/bat"
[ ! -f "$HOME/.local/bin/fd" ] && ln -sf /usr/bin/fdfind "$HOME/.local/bin/fd"

# 4. Instalar mise (se ainda não instalado)
echo "--> Verificando mise..."
if ! command -v mise &> /dev/null && [ ! -f "$HOME/.local/bin/mise" ]; then
    curl -fsSL https://mise.jdx.dev/install.sh | sh
fi

# 5. Instalar Oh My Zsh
echo "--> Configurando Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# 6. Tema Powerlevel10k e Plugins (incluindo zsh-histdb exigido pelo seu .zshrc)
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

echo "--> Baixando tema Powerlevel10k..."
if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
fi

echo "--> Baixando plugins do Zsh..."
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# Plugin específico que estava no seu .zshrc
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-histdb" ]; then
    echo "--> Baixando plugin zsh-histdb..."
    git clone https://github.com/larkery/zsh-histdb "$ZSH_CUSTOM/plugins/zsh-histdb"
fi

# 7. Criar links simbólicos a partir de ~/dotfiles/home/
echo "--> Vinculando arquivos da home..."
ln -sf "$HOME/dotfiles/home/.zshrc" "$HOME/.zshrc"
ln -sf "$HOME/dotfiles/home/.p10k.zsh" "$HOME/.p10k.zsh"
[ -f "$HOME/dotfiles/home/.gitconfig" ] && ln -sf "$HOME/dotfiles/home/.gitconfig" "$HOME/.gitconfig"

# 8. Definir Zsh como shell padrão
if [ "$SHELL" != "$(which zsh)" ]; then
    echo "--> Definindo Zsh como shell padrão..."
    sudo chsh -s "$(which zsh)" "$USER"
fi

echo "=== Instalação base concluída! ==="