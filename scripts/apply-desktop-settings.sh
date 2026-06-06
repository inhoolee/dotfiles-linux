#!/usr/bin/env sh
set -u

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
export REPO_ROOT

DRY_RUN=0
export DRY_RUN

. "$REPO_ROOT/scripts/lib/ui.sh"
. "$REPO_ROOT/scripts/lib/desktop.sh"

case "${1:-}" in
  --dry-run)
    DRY_RUN=1
    export DRY_RUN
    ;;
  -h|--help)
    printf 'Usage: scripts/apply-desktop-settings.sh [--dry-run]\n'
    exit 0
    ;;
  '')
    ;;
  *)
    die "Unknown option: $1"
    ;;
esac

show_desktop_status
if ask_yes_no "Apply desktop settings for the detected environment?" n; then
  apply_desktop_settings
fi
