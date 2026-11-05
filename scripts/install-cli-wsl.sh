cat << 'EOF' > ~/dotfiles/install-cli-wsl.sh
#!/usr/bin/env bash
set -e

echo "=== Configurando ambiente CLI no Ubuntu (WSL) ==="

# 1. Atualização e pacotes essenciais via APT
echo "--> Atualizando repositórios e instalando dependências base..."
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

# Ajustar compatibilidade do bat e fd no Debian/Ubuntu (criando alias/links no bin local)
mkdir -p ~/.local/bin
[ ! -f ~/.local/bin/bat ] && ln -sf /usr/bin/batcat ~/.local/bin/bat
[ ! -f ~/.local/bin/fd ] && ln -sf /usr/bin/fdfind ~/.local/bin/fd

# 2. Instalação do mise (gerenciador de runtime: Python, Node, etc.)
echo "--> Configurando mise..."
if ! command -v mise &> /dev/null; then
    curl -fsSL https://mise.jdx.dev/install.sh | sh
fi

# 3. Instalação do Oh My Zsh
echo "--> Configurando Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# 4. Plugins e Tema Powerlevel10k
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

# 5. Link simbólico dos seus dotfiles (se presentes no repo)
echo "--> Vinculando dotfiles..."
[ -f "$HOME/dotfiles/.zshrc" ] && ln -sf "$HOME/dotfiles/.zshrc" "$HOME/.zshrc"
[ -f "$HOME/dotfiles/.p10k.zsh" ] && ln -sf "$HOME/dotfiles/.p10k.zsh" "$HOME/.p10k.zsh"

# 6. Definir o Zsh como shell padrão
if [ "$SHELL" != "$(which zsh)" ]; then
    echo "--> Definindo Zsh como shell padrão..."
    chsh -s "$(which zsh)"
fi

echo "=== Configuração concluída com sucesso! ==="
EOF