#!/usr/bin/env sh
set -u

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
export REPO_ROOT

DRY_RUN=0
INSTALL_PACKAGES=1
export DRY_RUN INSTALL_PACKAGES

. "$REPO_ROOT/scripts/lib/ui.sh"
. "$REPO_ROOT/scripts/lib/detect.sh"
. "$REPO_ROOT/scripts/lib/groups.sh"
. "$REPO_ROOT/scripts/lib/packages.sh"
. "$REPO_ROOT/scripts/lib/link.sh"
. "$REPO_ROOT/scripts/lib/desktop.sh"
. "$REPO_ROOT/scripts/lib/system.sh"

PROFILE=
DEFAULT_GROUPS=
SELECTED_GROUPS=

usage() {
  cat <<'USAGE'
Usage: ./install.sh [options]

Options:
  --dry-run      Print actions without installing packages or changing files.
  --install      Install selected package groups. This is the default.
  --no-install   Skip package installation and only offer configuration links.
  -h, --help     Show this help.

The installer is interactive by design. It asks before changing default shells,
Git config, desktop settings, and any existing dotfile target.
USAGE
}

parse_args() {
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --dry-run)
        DRY_RUN=1
        ;;
      --install)
        INSTALL_PACKAGES=1
        ;;
      --no-install)
        INSTALL_PACKAGES=0
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        die "Unknown option: $1"
        ;;
    esac
    shift
  done
  export DRY_RUN INSTALL_PACKAGES
}

select_profile() {
  default_profile=development

  while :; do
    info "Profiles"
    printf '  1) minimal\n'
    printf '  2) desktop\n'
    printf '  3) laptop\n'
    printf '  4) server\n'
    printf '  5) development\n'
    printf '  6) custom\n'
    printf 'Select profile [%s]: ' "$default_profile"
    read_answer
    answer=${REPLY:-$default_profile}

    case "$answer" in
      1|minimal) PROFILE=minimal; break ;;
      2|desktop) PROFILE=desktop; break ;;
      3|laptop) PROFILE=laptop; break ;;
      4|server) PROFILE=server; break ;;
      5|development|dev) PROFILE=development; break ;;
      6|custom) PROFILE=custom; break ;;
      *) warn "Choose a profile number or name." ;;
    esac
  done

  DEFAULT_GROUPS=$(profile_groups "$PROFILE")
}

prompt_group() {
  group=$1
  default_answer=n
  if contains_word "$DEFAULT_GROUPS" "$group"; then
    default_answer=y
  fi

  if ask_yes_no "Install $(group_label "$group")?" "$default_answer"; then
    SELECTED_GROUPS=$(append_word "$SELECTED_GROUPS" "$group")
  fi
}

select_package_groups() {
  SELECTED_GROUPS=

  info "Base packages"
  prompt_group base
  prompt_group cli
  prompt_group prompt-starship

  info "Shells"
  prompt_group shell-fish
  prompt_group shell-bash
  prompt_group shell-zsh

  info "Editors"
  prompt_group editor-nvim
  prompt_group editor-vim
  prompt_group editor-helix

  info "Terminals"
  prompt_group terminal-alacritty
  prompt_group terminal-kitty
  prompt_group terminal-wezterm

  info "Developer tools"
  prompt_group dev-python
  prompt_group dev-c
  prompt_group dev-node
  prompt_group dev-rust
  prompt_group dev-go
  prompt_group containers

  info "Machine roles"
  prompt_group desktop
  prompt_group laptop
  prompt_group server

  if [ -z "$SELECTED_GROUPS" ]; then
    warn "No package groups selected."
  else
    info "Selected groups: $SELECTED_GROUPS"
  fi
}

link_tags_from_groups() {
  tags="core git"

  for group in $SELECTED_GROUPS; do
    case "$group" in
      cli)
        tags=$(append_word "$tags" cli)
        ;;
      shell-fish|editor-nvim|terminal-alacritty|prompt-starship)
        tags=$(append_word "$tags" "$group")
        ;;
    esac
  done

  printf '%s\n' "$tags"
}

run_installer() {
  detect_platform
  print_platform_summary

  if [ "$DRY_RUN" = 1 ]; then
    warn "Dry-run mode is enabled. No packages, files, shell, Git, or desktop settings will be changed."
  fi

  select_profile
  select_package_groups

  if [ "$INSTALL_PACKAGES" = 1 ]; then
    install_packages_for_groups "$SELECTED_GROUPS"
  else
    warn "Package installation disabled by --no-install."
  fi

  link_tags=$(link_tags_from_groups)
  if ask_yes_no "Symlink dotfiles for selected tools?" y; then
    apply_links "$link_tags"
  fi

  configure_git_global

  show_desktop_status
  if ask_yes_no "Apply desktop settings for the detected environment?" n; then
    apply_desktop_settings
  fi

  if contains_word "$SELECTED_GROUPS" shell-fish; then
    configure_default_shell fish
  elif contains_word "$SELECTED_GROUPS" shell-zsh; then
    configure_default_shell zsh
  fi

  ok "Installer finished."
}

parse_args "$@"
run_installer
