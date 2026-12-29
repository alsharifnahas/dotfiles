#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
os_id="$(uname -s)"
packages=(zsh starship git codex tmux drift)
if [[ "$os_id" == Darwin ]]; then
  packages+=(iterm2)
fi
dry_run=0

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--dry-run] [--help]

Install supported dependencies, check for file conflicts, and Stow the
selected packages into the current user's home directory. Existing conflicts
are backed up and left untouched; resolve them before rerunning.
USAGE
}

say() { printf '%s\n' "$*"; }
fail() { say "ERROR: $*" >&2; exit 1; }

while (($#)); do
  case "$1" in
    --dry-run) dry_run=1 ;;
    --help|-h) usage; exit 0 ;;
    *) fail "Unknown option: $1" ;;
  esac
  shift
done

resolve_link() {
  local link_path="$1" link_target link_dir
  link_target="$(readlink "$link_path")" || return 1
  if [[ "$link_target" == /* ]]; then
    printf '%s\n' "$(cd -- "$(dirname -- "$link_target")" && pwd -P)/$(basename -- "$link_target")"
  else
    link_dir="$(cd -- "$(dirname -- "$link_path")" && cd -- "$(dirname -- "$link_target")" && pwd -P)"
    printf '%s\n' "$link_dir/$(basename -- "$link_target")"
  fi
}

check_conflicts() {
  local conflicts=0 source_file relative target expected actual backup_root backup_file
  backup_root="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-backups/$(date '+%Y-%m-%d-%H%M%S')"

  for package in "${packages[@]}"; do
    while IFS= read -r -d '' source_file; do
      relative="${source_file#"$repo_dir/$package/"}"
      target="$HOME/$relative"
      expected="$(cd -- "$(dirname -- "$source_file")" && pwd -P)/$(basename -- "$source_file")"

      if [[ -L "$target" ]]; then
        actual="$(resolve_link "$target" 2>/dev/null || true)"
        [[ "$actual" == "$expected" ]] && continue
      elif [[ ! -e "$target" ]]; then
        continue
      fi

      conflicts=$((conflicts + 1))
      say "Conflict: $target"
      if ((dry_run)); then
        say "  Dry run: would preserve a backup under $backup_root/$relative and stop."
      elif [[ -f "$target" || -L "$target" ]]; then
        backup_file="$backup_root/$relative"
        mkdir -p -- "$(dirname -- "$backup_file")"
        cp -pP -- "$target" "$backup_file"
        say "  Backup created: $backup_file"
      else
        say "  Left in place; directory conflicts are not copied because they may contain application data."
      fi
    done < <(find "$repo_dir/$package" \( -type f -o -type l \) -print0)
  done

  if ((conflicts)); then
    say "Resolve these conflicts without deleting their backups, then rerun install.sh."
    return 1
  fi
}

install_dependencies() {
  local formula package
  local missing=()

  if [[ "$os_id" == Darwin ]]; then
    command -v brew >/dev/null 2>&1 || fail "Homebrew is required on macOS; install it, then rerun this script."
    for formula in stow tmux starship zsh-syntax-highlighting nvm; do
      brew list --versions "$formula" >/dev/null 2>&1 || missing+=("$formula")
    done
    if ! command -v drift >/dev/null 2>&1 && ! brew list --versions aymanbagabas/tap/drift >/dev/null 2>&1; then
      missing+=(aymanbagabas/tap/drift)
    fi
    if ((${#missing[@]})); then
      if ((dry_run)); then
        say "Dry run: Homebrew would install: ${missing[*]}"
      else
        brew install "${missing[@]}"
      fi
    fi
  elif [[ "$os_id" == Linux ]]; then
    [[ -r /etc/os-release ]] || fail "Cannot identify this Linux distribution."
    # shellcheck disable=SC1091
    source /etc/os-release
    [[ "${ID:-}" == ubuntu ]] || fail "Only Ubuntu is supported by this installer on Linux."
    for package in stow tmux zsh zsh-syntax-highlighting; do
      dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -q 'install ok installed' || missing+=("$package")
    done
    if ! command -v drift >/dev/null 2>&1 && [[ ! -x "$HOME/.local/bin/drift" ]] && ! command -v cargo >/dev/null 2>&1; then
      missing+=(cargo)
    fi
    if ! command -v starship >/dev/null 2>&1; then
      if command -v apt-cache >/dev/null 2>&1 && apt-cache show starship >/dev/null 2>&1; then
        missing+=(starship)
      else
        say "Starship is not available from the configured apt sources; its prompt initialization is skipped until installed."
      fi
    fi
    if ((${#missing[@]})); then
      if ((dry_run)); then
        say "Dry run: apt would install: ${missing[*]}"
      else
        if ((EUID == 0)); then
          apt-get update
          DEBIAN_FRONTEND=noninteractive apt-get install -y "${missing[@]}"
        else
          command -v sudo >/dev/null 2>&1 || fail "Install packages as root or install sudo."
          sudo apt-get update
          sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "${missing[@]}"
        fi
      fi
    fi
    if ! [[ -s "$HOME/.config/nvm/nvm.sh" ]]; then
      say "NVM is not installed in ~/.config/nvm; Node commands will need NVM installed separately."
    fi
  else
    fail "Unsupported operating system: $os_id"
  fi
}

install_drift() {
  local formula="aymanbagabas/tap/drift"

  if command -v drift >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/drift" ]]; then
    say "Drift is already installed."
    return
  fi

  if ((dry_run)); then
    if [[ "$os_id" == Darwin ]]; then
      say "Dry run: Homebrew would install $formula."
    else
      say "Dry run: Cargo would install drift-diff under ~/.local/bin."
    fi
    return
  fi

  if [[ "$os_id" == Darwin ]]; then
    brew install "$formula"
  else
    command -v cargo >/dev/null 2>&1 || fail "Cargo is required to install Drift on Ubuntu."
    cargo install --root "$HOME/.local" drift-diff
  fi

  if ! command -v drift >/dev/null 2>&1 && [[ ! -x "$HOME/.local/bin/drift" ]]; then
    fail "Drift installation completed without a drift executable on PATH or ~/.local/bin."
  fi
  say "Drift is installed."
}

install_drift_completion() {
  local drift_bin completion_dir completion_file temporary_file
  drift_bin="$(command -v drift 2>/dev/null || true)"
  [[ -n "$drift_bin" ]] || drift_bin="$HOME/.local/bin/drift"
  [[ -x "$drift_bin" ]] || fail "Cannot generate Drift Zsh completion; drift executable not found."

  completion_dir="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
  completion_file="$completion_dir/_drift"
  temporary_file="$completion_file.tmp.$$"
  mkdir -p -- "$completion_dir"
  "$drift_bin" --completions zsh > "$temporary_file"
  mv -f -- "$temporary_file" "$completion_file"
  say "Installed Drift Zsh completion at $completion_file."
}

check_conflicts || exit 1
install_dependencies
install_drift

if ! command -v stow >/dev/null 2>&1; then
  if ((dry_run)); then
    say "GNU Stow is missing; link simulation will run after dependencies are installed."
    exit 0
  fi
  fail "GNU Stow is still unavailable after dependency checks."
fi

if ((dry_run)); then
  say "Stow dry run for: ${packages[*]}"
  stow --dir="$repo_dir" --target="$HOME" --no-folding --simulate --verbose "${packages[@]}"
  say "Dry run: Drift Zsh completion would be generated under ${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions/ after installation."
  say "Dry run complete; no symlinks were changed."
  exit 0
fi

mkdir -p -- "${XDG_STATE_HOME:-$HOME/.local/state}/zsh" \
  "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
say "Checking Stow plan..."
stow --dir="$repo_dir" --target="$HOME" --no-folding --simulate --verbose "${packages[@]}"
say "Applying Stow packages: ${packages[*]}"
stow --dir="$repo_dir" --target="$HOME" --no-folding --verbose "${packages[@]}"
install_drift_completion
say "Dotfiles installed successfully."
