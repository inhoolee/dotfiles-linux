# Cross-Distro Dotfiles

Interactive Linux dotfiles installer for CachyOS/Arch plus Debian/Ubuntu,
Fedora, Alpine, and openSUSE.

The repo uses shared dotfiles under `home/` and distro-specific package lists
under `packages/`. The installer is safe to rerun: existing correct symlinks are
skipped, and existing files are replaced only after an explicit prompt.

## Quick Start

```sh
./install.sh --dry-run
./install.sh
```

Defaults match the current preferred setup:

- Shell: fish
- Editor: Neovim
- Terminal: Alacritty
- Development: Python and C/C++
- Primary distro: CachyOS, handled as the Arch package family

## Repository Structure

```text
.
|-- install.sh
|-- README.md
|-- desktop/
|   `-- README.md
|-- home/
|   |-- .config/
|   |   |-- alacritty/alacritty.toml
|   |   |-- fish/
|   |   |-- git/ignore
|   |   |-- nvim/init.lua
|   |   `-- starship.toml
|   |-- .editorconfig
|   `-- .tmux.conf
|-- links/
|   `-- default.links
|-- packages/
|   |-- alpine/
|   |-- arch/
|   |-- debian/
|   |-- fedora/
|   `-- opensuse/
|-- profiles/
|   |-- minimal.groups
|   |-- desktop.groups
|   |-- laptop.groups
|   |-- server.groups
|   |-- development.groups
|   `-- custom.groups
`-- scripts/
    |-- apply-desktop-settings.sh
    |-- detect.sh
    |-- install-packages.sh
    |-- link-dotfiles.sh
    `-- lib/
```

## Installer Flow

`install.sh` does the following:

1. Detects `/etc/os-release` and the package manager.
2. Asks for a profile: `minimal`, `desktop`, `laptop`, `server`,
   `development`, or `custom`.
3. Asks which package groups to install.
4. Installs selected packages unless `--no-install` or `--dry-run` is used.
5. Asks whether to symlink dotfiles for selected tools.
6. Asks before changing global Git config.
7. Detects the current desktop/session and asks before applying settings.
8. Asks before changing the default shell.

## Profiles

Profiles are just package-group defaults in `profiles/*.groups`.

- `minimal`: base CLI, fish, Neovim.
- `desktop`: minimal plus Alacritty, Starship, desktop integration.
- `laptop`: desktop plus laptop power tools.
- `server`: CLI, fish, Neovim, Python, C/C++, server tools.
- `development`: CLI, fish, Neovim, Alacritty, Python, C/C++, containers.
- `custom`: no defaults; every group is prompted.

Edit these files to make profiles more or less opinionated.

## Package Lists

Package files live at:

```text
packages/<family>/<group>.txt
```

Supported families:

- `arch`: CachyOS, Arch, EndeavourOS, Manjaro
- `debian`: Debian, Ubuntu, Linux Mint, Pop!_OS
- `fedora`: Fedora and close derivatives
- `alpine`: Alpine
- `opensuse`: openSUSE Leap/Tumbleweed

The installer ignores blank lines and comments. Keep private repositories,
tokens, machine-specific credentials, and secrets out of package files.

## Dotfile Links

`links/default.links` maps repo files to home-directory targets:

```text
tag|source under home/|target under $HOME|description
```

Example:

```text
editor-nvim|.config/nvim/init.lua|.config/nvim/init.lua|Neovim configuration
```

The installer creates absolute symlinks from `$HOME` to this repository.

## Backup Policy

This repo follows the requested policy: no automatic backup files. Use Git for
history.

Existing files are handled like this:

- If the target is already the correct symlink, it is skipped.
- If the target does not exist, the symlink is created.
- If the target exists, the installer asks before replacing it.
- `--dry-run` prints what would happen without changing files.

## Helper Scripts

```sh
scripts/detect.sh
scripts/install-packages.sh --dry-run base cli shell-fish editor-nvim
scripts/link-dotfiles.sh --dry-run core cli shell-fish editor-nvim
scripts/apply-desktop-settings.sh --dry-run
```

## Secrets

Do not store secrets in this repository. Keep these out:

- SSH private keys
- GPG private keys
- API tokens
- `.env` files with real credentials
- cloud or package registry credentials
- browser profiles

Use `.env.example` files, password managers, `age`, `pass`, or host-local files
outside this repository for secret material.
