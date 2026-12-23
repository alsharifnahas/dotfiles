# Dotfiles

This repository manages selected home-directory configuration with GNU Stow.
Each top-level directory is a package whose contents mirror paths beneath
`$HOME`. The repository is local for now; it has no remote and no initial
commit.

## Packages

```text
dotfiles/
├── codex/.codex/config.toml       # selected Codex settings only
├── git/.config/git/config         # Git defaults and identity
├── starship/.config/starship.toml # portable prompt theme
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

The installer uses Homebrew for GNU Stow, Starship, zsh-syntax-highlighting,
and NVM when missing. It never changes the login shell. Existing target files
are backed up under `~/.local/state/dotfiles-backups/` and left untouched; the
installer stops so you can compare and resolve each conflict.

## Install on Ubuntu

Place the repository at `~/dotfiles`, review the package contents, then run:

```sh
cd ~/dotfiles
./install.sh --dry-run
./install.sh
```

The installer uses apt for GNU Stow, Zsh, and zsh-syntax-highlighting, and
installs Starship from apt when available. It does not connect to or configure
another machine, change the login shell, or install Node versions. Install
NVM separately under `~/.config/nvm` if you want the same Node workflow. The
Zsh config selects Apple Silicon, Intel Homebrew, or Linuxbrew paths when
present, and skips Starship initialization if the command is unavailable.

The Git config retains the current Mac `safe.directory` path. Review that
entry on another machine and update or remove it if it is not applicable.
Codex project trust paths in the selected config are also machine-specific;
review them before using this package on Ubuntu.

## Manage packages

From `~/dotfiles`:

```sh
# Preview all package links
stow --no-folding --simulate --verbose -t "$HOME" zsh starship git codex

# Add or update links
stow --no-folding -t "$HOME" zsh starship git codex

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
stow --no-folding -D -t "$HOME" zsh starship git codex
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
