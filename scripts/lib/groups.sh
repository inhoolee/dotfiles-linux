#!/usr/bin/env sh

contains_word() {
  haystack=$1
  needle=$2

  for word in $haystack; do
    if [ "$word" = "$needle" ]; then
      return 0
    fi
  done

  return 1
}

append_word() {
  haystack=$1
  needle=$2

  if contains_word "$haystack" "$needle"; then
    printf '%s\n' "$haystack"
  elif [ -z "$haystack" ]; then
    printf '%s\n' "$needle"
  else
    printf '%s %s\n' "$haystack" "$needle"
  fi
}

profile_groups() {
  profile=$1
  profile_file="$REPO_ROOT/profiles/$profile.groups"

  if [ ! -r "$profile_file" ]; then
    printf '\n'
    return
  fi

  sed 's/#.*//' "$profile_file" | sed '/^[[:space:]]*$/d' | tr '\n' ' '
  printf '\n'
}

group_label() {
  case "$1" in
    base) printf 'base system tools' ;;
    cli) printf 'recommended CLI tools' ;;
    prompt-starship) printf 'Starship prompt' ;;
    shell-fish) printf 'fish shell' ;;
    shell-bash) printf 'bash shell' ;;
    shell-zsh) printf 'zsh shell' ;;
    editor-nvim) printf 'Neovim' ;;
    editor-vim) printf 'Vim' ;;
    editor-helix) printf 'Helix' ;;
    terminal-alacritty) printf 'Alacritty terminal' ;;
    terminal-kitty) printf 'Kitty terminal' ;;
    terminal-wezterm) printf 'WezTerm terminal' ;;
    dev-python) printf 'Python development tools' ;;
    dev-c) printf 'C/C++ development tools' ;;
    dev-node) printf 'Node.js development tools' ;;
    dev-rust) printf 'Rust development tools' ;;
    dev-go) printf 'Go development tools' ;;
    containers) printf 'container tools' ;;
    desktop) printf 'desktop integration tools' ;;
    laptop) printf 'laptop power and hardware tools' ;;
    server) printf 'server administration tools' ;;
    *) printf '%s' "$1" ;;
  esac
}
