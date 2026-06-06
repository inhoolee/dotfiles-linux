#!/usr/bin/env sh

add_shell_to_etc_shells() {
  shell_path=$1

  if grep -qx "$shell_path" /etc/shells 2>/dev/null; then
    return 0
  fi

  if [ "${DRY_RUN:-0}" = 1 ]; then
    printf 'DRY-RUN: add %s to /etc/shells\n' "$shell_path"
    return 0
  fi

  if [ "$(id -u)" -eq 0 ]; then
    printf '%s\n' "$shell_path" >> /etc/shells
  elif command -v sudo >/dev/null 2>&1; then
    printf '%s\n' "$shell_path" | sudo tee -a /etc/shells >/dev/null
  else
    die "Cannot add $shell_path to /etc/shells without root privileges or sudo."
  fi
}

configure_default_shell() {
  shell_name=$1
  shell_path=$(command -v "$shell_name" 2>/dev/null || printf '')

  if [ -z "$shell_path" ]; then
    warn "$shell_name is not installed or not on PATH; cannot change default shell."
    return 0
  fi

  current_shell=${SHELL:-}
  user_name=${USER:-$(id -un)}

  if command -v getent >/dev/null 2>&1; then
    login_shell=$(getent passwd "$user_name" | awk -F: '{print $7}')
    if [ -n "$login_shell" ]; then
      current_shell=$login_shell
    fi
  fi

  if [ "$current_shell" = "$shell_path" ]; then
    ok "Default shell already appears to be $shell_name."
    return 0
  fi

  if ! ask_yes_no "Change default shell for $user_name to $shell_path?" n; then
    return 0
  fi

  if ! grep -qx "$shell_path" /etc/shells 2>/dev/null; then
    if ask_yes_no "Add $shell_path to /etc/shells first?" y; then
      add_shell_to_etc_shells "$shell_path"
    else
      warn "Skipped shell change because $shell_path is not listed in /etc/shells."
      return 0
    fi
  fi

  run_or_dry chsh -s "$shell_path" "$user_name"
}

configure_git_global() {
  if ! command -v git >/dev/null 2>&1; then
    warn "Git is not installed; skipping Git config prompt."
    return 0
  fi

  if ! ask_yes_no "Configure Git global defaults in ~/.gitconfig?" n; then
    return 0
  fi

  run_or_dry git config --global core.excludesfile "$HOME/.config/git/ignore"
  run_or_dry git config --global init.defaultBranch main
  run_or_dry git config --global pull.ff only
}
