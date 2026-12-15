# XDG Exports
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$UID}"
[[ -d "$XDG_STATE_HOME/zsh" ]] || mkdir -p "$XDG_STATE_HOME/zsh"

# PATH Management
typeset -U path PATH

# NPM Exports
export NPM_CONFIG_INIT_MODULE="$XDG_CONFIG_HOME"/npm/config/npm-init.js
export NPM_CONFIG_CACHE="$XDG_CACHE_HOME"/npm
export NPM_CONFIG_TMP="$XDG_RUNTIME_DIR"/npm

# Personal Exports
export MANPAGER="nvim +Man!"
export EDITOR="nvim"
export VISUAL="nvim"
export FZF_DEFAULT_OPTS='--layout=reverse'
export PATH="$HOME/.local/bin:$PATH"

# Rust Stuff
export RUSTUP_HOME="$XDG_DATA_HOME"/rustup
export CARGO_HOME="$XDG_DATA_HOME"/cargo
export PATH="$CARGO_HOME/bin:$PATH"

# xdg-ninja fixes
export XCURSOR_PATH=/usr/share/icons:$XDG_DATA_HOME/icons

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Add in PowerLevel10K
zinit ice depth=1; zinit light romkatv/powerlevel10k

# Add deja
zinit ice wait lucid depth=1 pick"deja.plugin.zsh"
zinit light geo-fer/deja

# Add in other zsh plugins
zinit light zsh-users/zsh-completions
zinit light Aloxaf/fzf-tab
zinit light zsh-users/zsh-syntax-highlighting

# Add in snippets
zinit snippet OMZP::command-not-found
zinit snippet OMZP::sudo

# Load Completions
autoload -Uz compinit

# Move .zcompdump
if [[ ! -d $XDG_CACHE_HOME/zsh ]]; then
   mkdir -p "$XDG_CACHE_HOME"/zsh
fi
if [[ -f "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION" ]]; then
  compinit -C -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
else
  compinit -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
fi

zinit cdreplay -q

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

bindkey -v
KEYTIMEOUT=1

# Copy ZLE yank buffer to KDE clipboard
function clipboard-yank {
    zle .$WIDGET
    print -rn -- "$CUTBUFFER" | wl-copy
    zle -M "Copied $CUTBUFFER to clipboard"
}

# Vi-mode yank commands
zle -N vi-yank clipboard-yank
zle -N vi-yank-eol clipboard-yank
zle -N vi-yank-whole-line clipboard-yank
bindkey -M vicmd 'yy' vi-yank-whole-line
bindkey -M vicmd 'Y' vi-yank-eol

bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^f' forward-char
bindkey -M viins ' ' magic-space
bindkey '^xl' clear-screen
bindkey '^ ' fzf-tab-complete

# History
export HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=10000
SAVEHIST=10000

setopt SHARE_HISTORY
setopt HIST_IGNORE_SPACE
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt INC_APPEND_HISTORY
setopt NO_BEEP

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'lsd --tree --depth=2 -A --group-dirs=first --color=always --icon=always $realpath'
zstyle ':fzf-tab:*' fzf-flags --height=35%

# Shell integrations
eval "$(fzf --zsh)"
eval "$(zoxide init --cmd cd zsh)"

# Source my Aliases and Functions
source "$XDG_CONFIG_HOME/crilp/.functions"
source "$XDG_CONFIG_HOME/crilp/.aliases"
