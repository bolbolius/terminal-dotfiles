# --- Environment ---
typeset -U PATH path
export PATH="$HOME/.local/bin:$PATH"
export EDITOR='nano'
export VISUAL='nano'

# --- Antidote ---
ANTIDOTE_HOME="$HOME/.antidote"
if [[ ! -f $ANTIDOTE_HOME/antidote.zsh ]]; then
    print -P "%F{33}Installing %F{220}Antidote%F{33}...%f"
    command git clone --depth=1 https://github.com/mattmc3/antidote.git "$ANTIDOTE_HOME"
fi

zsh_plugins="${ZDOTDIR:-$HOME}/.zsh_plugins"
if [[ ! ${zsh_plugins}.zsh -nt ${zsh_plugins}.txt ]]; then
    (
        source "$ANTIDOTE_HOME/antidote.zsh"
        antidote bundle <"${zsh_plugins}.txt" >"${zsh_plugins}.zsh"
    )
fi

# --- fzf-tab ---
zstyle ':fzf-tab:*' apply-reset-options true
zstyle ':fzf-tab:complete:*' fzf-flags '--height=60%'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 -a --color=always "$realpath"'
zstyle ':fzf-tab:complete:*' fzf-preview '[[ -d $realpath ]] && eza -1 -a --color=always "$realpath" || head -n 100 "$realpath" 2>/dev/null'

# --- Plugins ---
zstyle ':omz:plugins:eza' 'dirs-first' yes
zstyle ':omz:plugins:eza' 'git-status' yes
zstyle ':omz:plugins:eza' 'header' yes
zstyle ':omz:plugins:eza' 'icons' yes

source "${zsh_plugins}.zsh"

# --- Options ---
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP
setopt GLOB_DOTS

# --- History ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY INC_APPEND_HISTORY SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_FIND_NO_DUPS HIST_REDUCE_BLANKS

# --- Completions ---
autoload -Uz compinit
ZCOMPDUMP="${ZDOTDIR:-$HOME}/.zcompdump"
if [[ -n "$ZCOMPDUMP"(#qN.m+1) ]]; then
  compinit
  zcompile "$ZCOMPDUMP" 2>/dev/null
else
  compinit -C
fi

# --- Shell Integrations ---
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"

# --- Navigation & Keybindings ---
autoload -U select-word-style
select-word-style bash

bindkey -e
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char

# Ctrl+Z foreground toggle
fancy-ctrl-z() {
  if [[ $#BUFFER -eq 0 ]]; then
    BUFFER="fg"
    zle accept-line
  else
    zle push-input
    zle clear-screen
  fi
}
zle -N fancy-ctrl-z
bindkey '^Z' fancy-ctrl-z

# --- Aliases ---
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

alias l='eza -lh --icons --git'
alias la='eza -lha --icons --git'
alias lt='eza --tree --level=2 --icons'

alias xi='sudo xbps-install -S'
alias xu='sudo xbps-install -Su'
alias xr='sudo xbps-remove -R'
alias xq='xbps-query -Rs'

function code() {
  command code-oss --ozone-platform-hint=auto --enable-features=WaylandWindowDecorations "$@" >/dev/null 2>&1 &!
}
alias code-oss='code'

# --- Banner & Prompt ---
(( $+commands[fastfetch] )) && [[ -o interactive ]] && fastfetch

if (( $+commands[starship] )); then
  _starship_init="${XDG_CACHE_HOME:-$HOME/.cache}/starship/init.zsh"
  if [[ ! -s $_starship_init || $commands[starship] -nt $_starship_init ]]; then
    mkdir -p "${_starship_init:h}"
    if starship init zsh >| "$_starship_init.tmp" 2>/dev/null &&
       [[ -s "$_starship_init.tmp" ]]; then
      mv -f "$_starship_init.tmp" "$_starship_init"
    fi
  fi
  if [[ -s $_starship_init ]]; then
    source "$_starship_init"
  else
    eval "$(starship init zsh)"
  fi
  unset _starship_init
  # starship drives RPROMPT with a second process; the clock comes from $fill
  RPROMPT=''
fi

starship-full() { export STARSHIP_CONFIG="$HOME/.config/starship-full.toml"; }
starship-lite() { export STARSHIP_CONFIG="$HOME/.config/starship.toml"; }

# opencode
export PATH=/home/meytili/.opencode/bin:$PATH
export PATH="$HOME/.local/share/npm/bin:$PATH"

# pnpm
export PNPM_HOME="/home/meytili/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end


export PATH="$PATH:/home/meytili/.local/bin:/home/meytili/.local/share/soar/bin"

source /usr/share/zsh/plugins/xbps-command-not-found/xbps-command-not-found.zsh
