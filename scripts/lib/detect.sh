#!/usr/bin/env sh

DOTFILES_OS_ID=unknown
DOTFILES_OS_LIKE=
DOTFILES_OS_PRETTY=unknown
DOTFILES_OS_FAMILY=unknown
DOTFILES_PM=unknown

detect_os_family() {
  probe=" $DOTFILES_OS_ID $DOTFILES_OS_LIKE "

  case "$probe" in
    *" cachyos "*|*" arch "*|*" artix "*|*" manjaro "*|*" endeavouros "*)
      DOTFILES_OS_FAMILY=arch
      ;;
    *" debian "*|*" ubuntu "*|*" linuxmint "*|*" pop "*|*" raspbian "*)
      DOTFILES_OS_FAMILY=debian
      ;;
    *" fedora "*|*" rhel "*|*" centos "*|*" rocky "*|*" almalinux "*)
      DOTFILES_OS_FAMILY=fedora
      ;;
    *" alpine "*)
      DOTFILES_OS_FAMILY=alpine
      ;;
    *" opensuse "*|*" suse "*|*" sles "*)
      DOTFILES_OS_FAMILY=opensuse
      ;;
    *)
      DOTFILES_OS_FAMILY=unknown
      ;;
  esac
}

detect_package_manager() {
  if command -v pacman >/dev/null 2>&1; then
    DOTFILES_PM=pacman
  elif command -v apt-get >/dev/null 2>&1; then
    DOTFILES_PM=apt
  elif command -v dnf >/dev/null 2>&1; then
    DOTFILES_PM=dnf
  elif command -v apk >/dev/null 2>&1; then
    DOTFILES_PM=apk
  elif command -v zypper >/dev/null 2>&1; then
    DOTFILES_PM=zypper
  else
    DOTFILES_PM=unknown
  fi
}

detect_platform() {
  ID=unknown
  ID_LIKE=
  PRETTY_NAME=unknown

  if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
  fi

  DOTFILES_OS_ID=$ID
  DOTFILES_OS_LIKE=${ID_LIKE:-}
  DOTFILES_OS_PRETTY=${PRETTY_NAME:-$ID}

  detect_os_family
  detect_package_manager

  export DOTFILES_OS_ID DOTFILES_OS_LIKE DOTFILES_OS_PRETTY DOTFILES_OS_FAMILY DOTFILES_PM
}

print_platform_summary() {
  info "Detected system"
  printf '  Distro:          %s\n' "$DOTFILES_OS_PRETTY"
  printf '  Distro family:   %s\n' "$DOTFILES_OS_FAMILY"
  printf '  Package manager: %s\n' "$DOTFILES_PM"

  if [ "$DOTFILES_OS_FAMILY" = unknown ]; then
    warn "Unsupported distro family. Package installation will be skipped unless you add package lists."
  fi

  if [ "$DOTFILES_PM" = unknown ]; then
    warn "No supported package manager detected. Package installation will be skipped."
  fi
}
