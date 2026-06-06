#!/usr/bin/env sh

if [ "${DOTFILES_COLOR:-auto}" != "never" ] && [ -t 1 ] && command -v tput >/dev/null 2>&1; then
  if [ "$(tput colors 2>/dev/null || printf 0)" -ge 8 ]; then
    UI_RESET=$(tput sgr0)
    UI_BOLD=$(tput bold)
    UI_RED=$(tput setaf 1)
    UI_GREEN=$(tput setaf 2)
    UI_YELLOW=$(tput setaf 3)
    UI_BLUE=$(tput setaf 4)
  else
    UI_RESET=
    UI_BOLD=
    UI_RED=
    UI_GREEN=
    UI_YELLOW=
    UI_BLUE=
  fi
else
  UI_RESET=
  UI_BOLD=
  UI_RED=
  UI_GREEN=
  UI_YELLOW=
  UI_BLUE=
fi

REPLY=

read_answer() {
  REPLY=
  if [ "${DOTFILES_FORCE_STDIN:-0}" != 1 ] && [ -e /dev/tty ]; then
    if { IFS= read -r REPLY < /dev/tty; } 2>/dev/null; then
      return 0
    fi
  fi

  IFS= read -r REPLY || REPLY=
}

info() {
  printf '%s%s%s\n' "$UI_BLUE" "$*" "$UI_RESET"
}

ok() {
  printf '%s%s%s\n' "$UI_GREEN" "$*" "$UI_RESET"
}

warn() {
  printf '%s%s%s\n' "$UI_YELLOW" "$*" "$UI_RESET" >&2
}

die() {
  printf '%s%s%s\n' "$UI_RED" "$*" "$UI_RESET" >&2
  exit 1
}

ask_yes_no() {
  prompt=$1
  default=${2:-n}

  while :; do
    case "$default" in
      y|Y|yes|YES) suffix='[Y/n]' ;;
      *) suffix='[y/N]' ;;
    esac

    printf '%s %s ' "$prompt" "$suffix"
    read_answer
    answer=${REPLY:-$default}

    case "$answer" in
      y|Y|yes|YES) return 0 ;;
      n|N|no|NO) return 1 ;;
      *) warn "Answer yes or no." ;;
    esac
  done
}

run_or_dry() {
  if [ "${DRY_RUN:-0}" = 1 ]; then
    printf 'DRY-RUN:'
    for arg in "$@"; do
      printf ' %s' "$arg"
    done
    printf '\n'
    return 0
  fi

  "$@"
}

run_root_or_dry() {
  if [ "$(id -u)" -eq 0 ]; then
    run_or_dry "$@"
    return $?
  fi

  if command -v sudo >/dev/null 2>&1; then
    run_or_dry sudo "$@"
    return $?
  fi

  die "This action needs root privileges, but sudo is not installed."
}
