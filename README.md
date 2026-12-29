# Dotfiles

This repository manages selected home-directory configuration with GNU Stow.
Each top-level directory is a package whose contents mirror paths beneath
`$HOME`.

## Packages

```text
dotfiles/
├── codex/.codex/config.toml       # selected Codex settings only
├── drift/.config/drift/config.toml # shared Drift diff viewer settings
├── git/.config/git/config         # Git defaults and identity
├── iterm2/Library/Application Support/iTerm2/
│   └── DynamicProfiles/dotfiles-profiles.json # macOS profile definitions
├── starship/.config/starship.toml # portable prompt theme
├── tmux/.config/tmux/tmux.conf   # shared pane navigation and copy mode
└── zsh/
    ├── .zshenv                    # sets ZDOTDIR and loads XDG environment
    └── .config/zsh/
        ├── .zshenv                # NVM/XDG variables and unique PATH
        └── .zshrc                 # vi mode, history, completion, tools
```

Stow creates symlinks from the matching home paths back into this repository.
Editing a managed file through its normal path edits the repository source.
The Zsh package deliberately links individual files, leaving history and
session data in place.

## iTerm2 on macOS

The `iterm2` package contains one Dynamic Profiles JSON file. GNU Stow links
it to `~/Library/Application Support/iTerm2/DynamicProfiles/`. The file has
exactly two profiles: `Default` is the parent with shared fonts, colors,
left Option Esc+, right Option Normal, keyboard mappings, cursor, and shell
settings; `Hotkey Window` inherits it using `Dynamic Profile Parent GUID` and
only overrides its drop-down window appearance and behavior. Its transparency,
blur, floating, animation, autohide, screen/space, and 80-by-25 dimensions
match the existing settings. The shared profile key mapping points to the new
Hotkey Window GUID.

The local iTerm preferences plist remains outside Git. It still contains the
existing Hotkey Window activation shortcut and the two original saved profiles.
They have been retained because live loading of the replacements has not yet
been confirmed; deleting them before that check could interrupt the shortcut.
After verifying both Dynamic Profiles in iTerm2, remove the redundant saved
profiles and move the activation fields (`Has Hotkey`, key code, modifier
flags, and shortcut characters) into the Dynamic `Hotkey Window` profile if
you want the JSON profile itself to own activation. Until then the local saved
Hotkey Window retains the working shortcut.

Dynamic Profiles manage profile-level settings. Global iTerm preferences,
including global key bindings, modifier remapping, and default-profile
selection, remain in the local preferences plist and are not stowed. The full
plist, app state, credentials, host-specific paths, and session data are
excluded from Git. See the [Dynamic Profiles documentation](https://iterm2.com/documentation-dynamic-profiles.html)
and [profile key settings](https://stage.iterm2.com/documentation-preferences-profiles-keys.html).

## XDG and local state

- Persistent configuration stays in `~/.config` (and selected Codex settings
  stay in `~/.codex/config.toml`).
- Zsh history stays at `~/.local/state/zsh/history`.
- Completion caches stay under `~/.cache/zsh/`.
- User executables remain under `~/.local/bin`.
- NVM versions, aliases, SSH data, credentials, application sessions, and
  caches are not managed here.

The repository `.gitignore` excludes history, sessions, credentials, keys,
caches, state, and backups. Only `~/.codex/config.toml` is managed; Codex auth,
conversation history, databases, logs, and runtime files remain in place.

## Install on a new Mac

1. Install Homebrew if needed, then place this repository at `~/dotfiles`.
2. Review the package files and any existing configuration conflicts.
3. Preview dependency and link operations:

   ```sh
   cd ~/dotfiles
   ./install.sh --dry-run
   ```

4. Install supported dependencies and create links:

   ```sh
   ./install.sh
   ```

The installer uses Homebrew for GNU Stow, tmux, Drift, Starship,
zsh-syntax-highlighting, and NVM when missing. Drift uses the official
`aymanbagabas/tap/drift` formula. On macOS the installer also stows `iterm2`.
It never changes the login shell. Existing target files
are backed up under `~/.local/state/dotfiles-backups/` and left untouched; the
installer stops so you can compare and resolve each conflict.

## Install on Ubuntu

Place the repository at `~/dotfiles`, review the package contents, then run:

```sh
cd ~/dotfiles
./install.sh --dry-run
./install.sh
```

The installer uses apt for GNU Stow, tmux, Zsh, zsh-syntax-highlighting, and
Cargo when needed, using Ubuntu's normal signed package sources. It installs
Drift from the official `drift-diff` Cargo package under `~/.local/bin`; this
avoids the Drift project's apt example, which marks its repository trusted
without signature verification. Starship is installed from apt when available.
Ubuntu does not install or stow iTerm2 configuration. The installer does not
connect to or configure another machine, change the login shell, or install Node versions. Install
NVM separately under `~/.config/nvm` if you want the same Node workflow. The
Zsh config selects Apple Silicon, Intel Homebrew, or Linuxbrew paths when
present, and skips Starship initialization if the command is unavailable.

The Git config retains the current Mac `safe.directory` path. Review that
entry on another machine and update or remove it if it is not applicable.
Codex project trust paths in the selected config are also machine-specific;
review them before using this package on Ubuntu.

## Terminal navigation

On macOS and Ubuntu, use Alt (Option configured as Meta on macOS) with
lowercase letters. In Codex, press and release Alt+Space before the next key.

| Scope | Keys | Action |
| --- | --- | --- |
| tmux | Alt+h / j / k / l | Focus left / down / up / right without a prefix |
| tmux | Ctrl+b then h / j / k / l | Same directions with the existing prefix |
| Codex | Alt+Space then Space or a | Open or focus Command Center |
| Codex | Alt+Space then o | Hide all sidebars and return to the conversation |
| Codex | Alt+Space then l or t | Open the sidebar chooser |
| Codex | Alt+Space then s | Restore, focus or hide sidebar content |
| Codex | Ctrl+/ | Switch between a side conversation and its parent |
| Codex | Alt+Space then ← / → | Focus the pane to the left / right |
| Codex | Alt+Space then k / j | Move up / down in the sidebar |
| Codex | Alt+Space then c | Focus the main composer |

Codex 0.180.0 keeps Command Center open on a second press. Use the right
arrow for pane focus because leader + l now opens the sidebar chooser.
Send a message in the main chat before starting a side chat.
The leader menu shows actions available in the current context.

Restart Codex after updating. New tmux servers read the file automatically.
To update a running server, run `tmux source-file ~/.config/tmux/tmux.conf`.
Check for an older `~/.tmux.conf` if the shared settings do not load.

## Drift diff viewer

Drift is installed by `install.sh` and deployed as the `drift` Stow package on
both macOS and Ubuntu. Its shared config enables One Dark, syntax and
word-level diff highlighting, line numbers, wrapping, and a persistent file
sidebar. Those options use Drift's documented TOML keys. Vim-style navigation
and mouse controls are built in, so the config does not add unsupported
keyboard or mouse options. Drift copies selections through OSC 52, including
over SSH; the existing tmux config already enables external clipboard support
and xterm clipboard features. No Git pager or Codex diff-viewer setting is
changed.

The installer generates Drift's Zsh completion under
`~/.local/share/zsh/site-functions/`; the Zsh config adds that XDG directory
before `compinit`.

Useful Drift keys:

| Key | Action |
| --- | --- |
| `j` / `k` | Move through the diff |
| `h` / `l` | Scroll horizontally |
| `[` / `]` | Previous / next file |
| `{` / `}` | Previous / next hunk |
| `w` | Toggle wrapping |
| `B` | Toggle file sidebar |
| `F` | Toggle live watch mode |
| `a` | Toggle untracked files |
| `q` | Quit |

To follow tracked and untracked changes in a repository:

```sh
drift -w -A
```

For a side-by-side Codex workflow, start in the repository and split tmux:

```sh
tmux split-window -h 'drift -w -A'
```

Run Codex in the other pane. Drift refreshes as files or the Git index change;
tmux's existing Alt+h/j/k/l bindings switch panes, and Codex keeps its native
Alt+Space leader. On Ubuntu, pull the updated dotfiles, run
`./install.sh --dry-run`, then `./install.sh` to install Drift and Stow its
config.

## Manage packages

From `~/dotfiles`:

```sh
# Preview all package links
stow --no-folding --simulate --verbose -t "$HOME" zsh starship git codex tmux drift

# Add or update links
stow --no-folding -t "$HOME" zsh starship git codex tmux drift

# Remove links for one package
stow --no-folding -D -t "$HOME" zsh

# Rebuild links after changing package layout
stow --no-folding -R -t "$HOME" zsh
```

To add a configuration, create its mirrored path under a package (for example,
`tool/.config/tool/config.toml`), check it for secrets and machine-specific
values, then preview and Stow that package. Keep credentials, local overrides,
runtime state, and generated files outside the repository.

## Update and restore

Edit a managed file at its normal home path or inside `~/dotfiles`, then review
the diff with `git diff`. Backups of configurations migrated on this Mac are
in `~/.local/state/dotfiles-backups/2026-12-18-1159/`.

To roll back the migration, first remove the links, then copy the backups back
to their original paths. For example:

```sh
cd ~/dotfiles
stow --no-folding -D -t "$HOME" zsh starship git codex tmux drift
cp -p ~/.local/state/dotfiles-backups/2026-12-18-1159/home-zshenv ~/.zshenv
cp -p ~/.local/state/dotfiles-backups/2026-12-18-1159/zsh-zshenv ~/.config/zsh/.zshenv
cp -p ~/.local/state/dotfiles-backups/2026-12-18-1159/zsh-zshrc ~/.config/zsh/.zshrc
cp -p ~/.local/state/dotfiles-backups/2026-12-18-1159/zsh-gitignore ~/.config/zsh/.gitignore
cp -p ~/.local/state/dotfiles-backups/2026-12-18-1159/starship.toml ~/.config/starship.toml
cp -p ~/.local/state/dotfiles-backups/2026-12-18-1159/git-config ~/.config/git/config
cp -p ~/.local/state/dotfiles-backups/2026-12-18-1159/codex-config.toml ~/.codex/config.toml
```

The final Codex restore may require the same filesystem permission used during
migration. Keep the repository and backups until you have verified the
restored shell and applications.

## Git review

The repository is initialized on `main` but intentionally has no commit or
remote. Review tracked candidates before the first commit:

```sh
cd ~/dotfiles
git status --short
git ls-files --cached --others --exclude-standard
git diff --no-index /dev/null .gitignore
```

After checking the files and secret exclusions, stage and commit them yourself.
Do not add SSH, GitHub CLI, Codex runtime/auth, history, backup, or application
state directories.
