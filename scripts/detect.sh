#!/usr/bin/env sh
set -u

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
export REPO_ROOT

. "$REPO_ROOT/scripts/lib/ui.sh"
. "$REPO_ROOT/scripts/lib/detect.sh"

detect_platform
print_platform_summary
