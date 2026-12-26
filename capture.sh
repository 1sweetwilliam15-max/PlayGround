#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL to capture.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to a directory outside the project source.}"

run() {
  local command="$1"
  printf '+ %q' "$command" >&2
  shift
  printf ' %q' "$@" >&2
  printf '\n' >&2
  /usr/bin/time -p "$command" "$@"
}

capture_path="$(realpath -m "$CAPTURE_DIR")"
case "$capture_path/" in
  "$PROJECT_DIR/"*) echo 'CAPTURE_DIR must be outside the project source.' >&2; exit 1 ;;
esac
[[ "$CAPTURE_URL" == http://* || "$CAPTURE_URL" == https://* ]] || { echo 'CAPTURE_URL must be an absolute HTTP(S) URL.' >&2; exit 1; }
export RUNTIME_DIR CAPTURE_URL CAPTURE_DIR="$capture_path"
# Treat rendered JavaScript/resource failures as defects, not successful screenshots.
export CAPTURE_STRICT="${CAPTURE_STRICT:-1}"
run mkdir -p "$CAPTURE_DIR"
run node "$RUNTIME_DIR/scripts/default-capture.mjs"
