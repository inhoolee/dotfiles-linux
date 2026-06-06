#!/usr/bin/env sh
set -u

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
export REPO_ROOT

DRY_RUN=0
export DRY_RUN

. "$REPO_ROOT/scripts/lib/ui.sh"
. "$REPO_ROOT/scripts/lib/detect.sh"
. "$REPO_ROOT/scripts/lib/packages.sh"

usage() {
  cat <<'USAGE'
Usage: scripts/install-packages.sh [--dry-run] group [group...]

Example:
  scripts/install-packages.sh --dry-run base cli shell-fish editor-nvim
USAGE
}

groups=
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
      groups="$groups $1"
      ;;
  esac
  shift
done

if [ -z "$groups" ]; then
  usage
  exit 1
fi

detect_platform
print_platform_summary
install_packages_for_groups "$groups"
