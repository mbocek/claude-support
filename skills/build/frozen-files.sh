#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: frozen-files.sh snapshot|verify <spec-file>" >&2
  exit 64
}

[ $# -eq 2 ] || usage
action="$1"
spec="$2"
[ -f "$spec" ] || { echo "spec not found: $spec" >&2; exit 66; }

snapshot="${TMPDIR:-/tmp}/$(basename "$spec").frozen.sha256"

if command -v sha256sum >/dev/null 2>&1; then
  hash_files() { sha256sum "$@"; }
  check_hashes() { sha256sum -c "$1"; }
else
  hash_files() { shasum -a 256 "$@"; }
  check_hashes() { shasum -a 256 -c "$1"; }
fi

frozen_paths() {
  awk '
    /^## / { in_frozen = ($0 == "## Frozen files"); next }
    in_frozen && match($0, /`[^`]+`/) { print substr($0, RSTART + 1, RLENGTH - 2) }
  ' "$spec"
}

case "$action" in
  snapshot)
    paths=()
    while IFS= read -r path; do paths+=("$path"); done < <(frozen_paths)
    if [ ${#paths[@]} -eq 0 ]; then
      : > "$snapshot"
      echo "no frozen files listed in $spec"
      exit 0
    fi
    hash_files "${paths[@]}" > "$snapshot"
    echo "recorded ${#paths[@]} frozen file(s)"
    ;;
  verify)
    [ -f "$snapshot" ] || { echo "no snapshot for $spec — run snapshot first" >&2; exit 66; }
    [ -s "$snapshot" ] || { echo "no frozen files listed in $spec"; exit 0; }
    check_hashes "$snapshot"
    ;;
  *) usage ;;
esac
