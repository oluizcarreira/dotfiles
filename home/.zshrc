
# =======================================================
# Powerlevel10k Instant Prompt
# =======================================================

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# =======================================================
# Oh My Zsh
# =======================================================

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="powerlevel10k/powerlevel10k"

# =======================================================
# Configuração dos plugins
# =======================================================

# SSH Agent
zstyle :omz:plugins:ssh-agent quiet yes
zstyle :omz:plugins:ssh-agent lazy yes

# Histórico
zstyle ':histdb:*' connect-options --defaults
zstyle ':histdb:*' lock-git-repos-on-connect true

# =======================================================
# Plugins
# =======================================================

plugins=(
  ssh-agent
  git
  docker
  docker-compose
  node
  python
  zsh-autosuggestions
  zsh-histdb
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# =======================================================
# mise
# =======================================================

if command -v mise &>/dev/null; then
  eval "$(mise activate zsh)"
elif [[ -x "$HOME/.local/bin/mise" ]]; then
  eval "$("$HOME/.local/bin/mise" activate zsh)"
fi

# =======================================================
# Aliases — PostgreSQL
# =======================================================

alias pgstart='pg_ctl -D "$(mise where postgres 2>/dev/null)/data" -l logfile start'
alias pgstop='pg_ctl -D "$(mise where postgres 2>/dev/null)/data" stop'
alias pgstatus='pg_ctl -D "$(mise where postgres 2>/dev/null)/data" status'

# =======================================================
# Aliases — Ferramentas modernas
# =======================================================

if command -v eza &>/dev/null; then
  alias ls='eza --icons=auto'
fi

if command -v bat &>/dev/null; then
  alias cat='bat --style=auto'
elif command -v batcat &>/dev/null; then
  alias cat='batcat --style=auto'
fi

# =======================================================
# Aliases — Distrobox
# =======================================================

if [[ ! -f /run/.containerenv && ! -f /.dockerenv ]] &&
   command -v distrobox &>/dev/null; then
  alias dev='distrobox enter dev-box -- zsh -l'
fi

# =======================================================
# Powerlevel10k
# =======================================================

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

