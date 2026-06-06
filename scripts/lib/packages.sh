#!/usr/bin/env sh

package_list_path() {
  family=$1
  group=$2
  printf '%s/packages/%s/%s.txt\n' "$REPO_ROOT" "$family" "$group"
}

append_package_file() {
  file=$1
  out=$2

  if [ -r "$file" ]; then
    sed 's/#.*//' "$file" | sed '/^[[:space:]]*$/d' >> "$out"
  fi
}

build_package_file() {
  groups=$1
  out=$2

  : > "$out"

  for group in $groups; do
    common_file=$(package_list_path common "$group")
    family_file=$(package_list_path "$DOTFILES_OS_FAMILY" "$group")
    append_package_file "$common_file" "$out"
    append_package_file "$family_file" "$out"
  done

  sort -u "$out" > "$out.sorted"
  mv "$out.sorted" "$out"
}

install_packages_for_groups() {
  groups=$1

  if [ -z "$groups" ]; then
    warn "No package groups selected; skipping package installation."
    return 0
  fi

  if [ "$DOTFILES_OS_FAMILY" = unknown ] || [ "$DOTFILES_PM" = unknown ]; then
    warn "Unsupported platform; skipping package installation."
    return 0
  fi

  tmp_packages=${TMPDIR:-/tmp}/dotfiles-packages.$$
  build_package_file "$groups" "$tmp_packages"

  if [ ! -s "$tmp_packages" ]; then
    warn "No packages found for selected groups on $DOTFILES_OS_FAMILY."
    rm -f "$tmp_packages"
    return 0
  fi

  info "Packages selected for $DOTFILES_OS_FAMILY:"
  sed 's/^/  /' "$tmp_packages"

  if ! ask_yes_no "Install these packages with $DOTFILES_PM?" y; then
    rm -f "$tmp_packages"
    return 0
  fi

  packages=$(cat "$tmp_packages")
  rm -f "$tmp_packages"

  case "$DOTFILES_PM" in
    pacman)
      # shellcheck disable=SC2086
      run_root_or_dry pacman -S --needed $packages
      ;;
    apt)
      run_root_or_dry apt-get update
      # shellcheck disable=SC2086
      run_root_or_dry apt-get install -y $packages
      ;;
    dnf)
      # shellcheck disable=SC2086
      run_root_or_dry dnf install -y $packages
      ;;
    apk)
      # shellcheck disable=SC2086
      run_root_or_dry apk add $packages
      ;;
    zypper)
      # shellcheck disable=SC2086
      run_root_or_dry zypper install -y $packages
      ;;
    *)
      warn "Package manager $DOTFILES_PM is not supported."
      ;;
  esac
}
