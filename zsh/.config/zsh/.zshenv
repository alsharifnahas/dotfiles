export NVM_DIR="$HOME/.config/nvm"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Keep PATH portable and avoid duplicate entries across inherited shell sessions.
typeset -U path PATH
path=("$HOME/.local/bin" $path)
