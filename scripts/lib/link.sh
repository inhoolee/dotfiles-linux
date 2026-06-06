#!/usr/bin/env sh

target_is_current_link() {
  source_path=$1
  target_path=$2

  if [ -L "$target_path" ] && [ "$(readlink "$target_path")" = "$source_path" ]; then
    return 0
  fi

  return 1
}

safe_remove_target() {
  target_path=$1

  case "$target_path" in
    "$HOME"/*)
      if [ "$target_path" = "$HOME/" ] || [ "$target_path" = "$HOME" ]; then
        die "Refusing to remove HOME."
      fi
      ;;
    *)
      die "Refusing to remove path outside HOME: $target_path"
      ;;
  esac

  rm -rf "$target_path"
}

link_one() {
  tag=$1
  source_rel=$2
  target_rel=$3
  description=$4

  source_path="$REPO_ROOT/home/$source_rel"
  target_path="$HOME/$target_rel"

  if [ ! -e "$source_path" ]; then
    warn "Missing source for $description: $source_path"
    return 0
  fi

  if target_is_current_link "$source_path" "$target_path"; then
    ok "Already linked: $target_rel"
    return 0
  fi

  if [ -e "$target_path" ] || [ -L "$target_path" ]; then
    warn "Existing target: $target_path"
    warn "No backup will be created. Keep this file in Git if you need history."
    if ! ask_yes_no "Replace existing $description with a symlink?" n; then
      warn "Skipped: $target_rel"
      return 0
    fi

    if [ "${DRY_RUN:-0}" = 1 ]; then
      printf 'DRY-RUN: remove %s\n' "$target_path"
    else
      safe_remove_target "$target_path"
    fi
  fi

  if [ "${DRY_RUN:-0}" = 1 ]; then
    printf 'DRY-RUN: mkdir -p %s\n' "$(dirname "$target_path")"
    printf 'DRY-RUN: ln -s %s %s\n' "$source_path" "$target_path"
    return 0
  fi

  mkdir -p "$(dirname "$target_path")"
  ln -s "$source_path" "$target_path"
  ok "Linked: $target_rel"
}

apply_links() {
  tags=$1
  manifest="$REPO_ROOT/links/default.links"

  if [ ! -r "$manifest" ]; then
    die "Missing link manifest: $manifest"
  fi

  info "Link tags: $tags"

  while IFS='|' read -r tag source target description; do
    case "$tag" in
      ''|\#*) continue ;;
    esac

    if contains_word "$tags" "$tag"; then
      link_one "$tag" "$source" "$target" "$description"
    fi
  done < "$manifest"
}
