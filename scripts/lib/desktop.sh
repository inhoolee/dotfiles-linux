#!/usr/bin/env sh

detect_current_desktop() {
  desktop=${XDG_CURRENT_DESKTOP:-}

  if [ -z "$desktop" ]; then
    desktop=${DESKTOP_SESSION:-}
  fi

  if [ -z "$desktop" ] && command -v pgrep >/dev/null 2>&1; then
    if pgrep -x gnome-shell >/dev/null 2>&1; then
      desktop=GNOME
    elif pgrep -x plasmashell >/dev/null 2>&1; then
      desktop=KDE
    elif pgrep -x Hyprland >/dev/null 2>&1; then
      desktop=Hyprland
    elif pgrep -x sway >/dev/null 2>&1; then
      desktop=Sway
    elif pgrep -x i3 >/dev/null 2>&1; then
      desktop=i3
    fi
  fi

  if [ -z "$desktop" ]; then
    desktop=unknown
  fi

  printf '%s\n' "$desktop"
}

show_desktop_status() {
  desktop=$(detect_current_desktop)
  info "Desktop environment"
  printf '  Current desktop/session: %s\n' "$desktop"
}

apply_desktop_settings() {
  desktop=$(detect_current_desktop)
  desktop_lc=$(printf '%s' "$desktop" | tr '[:upper:]' '[:lower:]')

  case "$desktop_lc" in
    *gnome*)
      if ! command -v gsettings >/dev/null 2>&1; then
        warn "GNOME detected, but gsettings is not available."
        return 0
      fi
      run_or_dry gsettings set org.gnome.desktop.interface color-scheme prefer-dark
      run_or_dry gsettings set org.gnome.desktop.interface clock-show-weekday true
      run_or_dry gsettings set org.gnome.desktop.interface show-battery-percentage true
      ;;
    *kde*|*plasma*)
      if command -v kwriteconfig6 >/dev/null 2>&1; then
        run_or_dry kwriteconfig6 --file kdeglobals --group General --key ColorScheme BreezeDark
      elif command -v kwriteconfig5 >/dev/null 2>&1; then
        run_or_dry kwriteconfig5 --file kdeglobals --group General --key ColorScheme BreezeDark
      else
        warn "KDE detected, but kwriteconfig is not available."
      fi
      ;;
    *hyprland*|*sway*|*i3*)
      warn "Window manager detected. No automatic desktop settings are applied for $desktop yet."
      warn "Add WM configs under home/.config when you are ready to manage them from this repo."
      ;;
    unknown)
      warn "Desktop environment could not be detected."
      ;;
    *)
      warn "No desktop settings recipe exists for: $desktop"
      ;;
  esac
}
