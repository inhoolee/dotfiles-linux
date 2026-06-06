# Desktop Settings

Desktop settings are intentionally conservative and are never applied without an
interactive prompt.

The current helper supports:

- GNOME: color scheme, weekday clock, battery percentage.
- KDE Plasma: Breeze Dark color scheme through `kwriteconfig6` or
  `kwriteconfig5` when available.
- Hyprland, Sway, and i3: detected only. No config is applied yet.

Add window-manager configs under `home/.config/<name>/` and then add them to
`links/default.links` when you want this repository to manage them.
