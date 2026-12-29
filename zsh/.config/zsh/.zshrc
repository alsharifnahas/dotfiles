# Portable Homebrew locations: Apple Silicon/Intel macOS or Linuxbrew.
if [[ -d /opt/homebrew/bin ]]; then
  path=(/opt/homebrew/bin $path)
elif [[ "$OSTYPE" == darwin* && -d /usr/local/bin ]]; then
  path=(/usr/local/bin $path)
elif [[ -d /home/linuxbrew/.linuxbrew/bin ]]; then
  path=(/home/linuxbrew/.linuxbrew/bin $path)
fi

# Persistent shared history lives outside dotfiles and Git repositories.
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_FIND_NO_DUPS EXTENDED_HISTORY

# 300 ms balances vi-mode responsiveness with escape-sequence and SSH support.
KEYTIMEOUT=30
bindkey -v

# Steady block in NORMAL mode; steady thin bar in INSERT mode.
function zle-keymap-select {
  case $KEYMAP in
    vicmd) printf '\e[2 q' ;;
    viins|main) printf '\e[6 q' ;;
  esac
}
zle -N zle-keymap-select

# Every new command line begins in NORMAL mode with a block cursor.
zle-line-init() {
  zle -K vicmd
  printf '\e[2 q'
}
zle -N zle-line-init

# Backspace works in INSERT mode; Ctrl+R searches history in both vi maps.
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^R' history-incremental-search-backward
bindkey -M vicmd '^R' history-incremental-search-backward

# j/k navigate command history in NORMAL mode (and multiline input).
bindkey -M vicmd 'j' down-line-or-history
bindkey -M vicmd 'k' up-line-or-history

# Initialize completion with its cache under XDG cache.
zsh_site_functions="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
[[ -d "$zsh_site_functions" ]] && fpath=("$zsh_site_functions" $fpath)
autoload -Uz compinit
ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
compinit -C -d "$ZSH_COMPDUMP"

# Load NVM on first Node/NVM command instead of selecting a version at startup.
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  _load_nvm() {
    unfunction nvm node npm npx corepack pnpm yarn 2>/dev/null
    if [[ -s "$NVM_DIR/nvm.sh" ]]; then
      . "$NVM_DIR/nvm.sh"
    else
      print -u2 -- "nvm not found at $NVM_DIR/nvm.sh"
      return 1
    fi
  }
  nvm() { _load_nvm && nvm "$@" }
  node() { _load_nvm && command node "$@" }
  npm() { _load_nvm && command npm "$@" }
  npx() { _load_nvm && command npx "$@" }
  corepack() { _load_nvm && command corepack "$@" }
  pnpm() { _load_nvm && command pnpm "$@" }
  yarn() { _load_nvm && command yarn "$@" }
fi

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# Keep syntax highlighting last so it wraps the final ZLE bindings.
if [[ -r /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [[ -r /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
