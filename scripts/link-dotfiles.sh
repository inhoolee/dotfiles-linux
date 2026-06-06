#!/usr/bin/env sh
set -u

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
export REPO_ROOT

DRY_RUN=0
export DRY_RUN

. "$REPO_ROOT/scripts/lib/ui.sh"
. "$REPO_ROOT/scripts/lib/groups.sh"
. "$REPO_ROOT/scripts/lib/link.sh"

usage() {
  cat <<'USAGE'
Usage: scripts/link-dotfiles.sh [--dry-run] tag [tag...]

Common tags:
  core cli shell-fish editor-nvim terminal-alacritty prompt-starship
USAGE
}

tags=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      export DRY_RUN
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      tags=$(append_word "$tags" "$1")
      ;;
  esac
  shift
done

if [ -z "$tags" ]; then
  usage
  exit 1
fi

apply_links "$tags"
