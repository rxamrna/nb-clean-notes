# shellcheck shell=bash
# Shared helpers for the notebook cleanup entry point.

die() {
  printf 'nb-clean: %s\n' "$*" >&2
  exit 2
}

usage() {
  cat <<'USAGE'
Usage: nb-clean [options] [PATH]

Options:
  --config FILE   Read cleanup policy from FILE.
  --write         Rewrite notebooks that contain stored outputs.
  --check         Exit 1 if any notebook would change.
  --quiet         Suppress per-file status lines.
  -h, --help      Show this help text.

PATH defaults to the current directory.
USAGE
}

require_python() {
  command -v python3 >/dev/null 2>&1 || die "python3 is required"
}

resolve_target() {
  local target="$1"
  [[ -d "$target" ]] || die "target is not a directory: $target"
  (cd -- "$target" && pwd)
}

maybe_backup() {
  local file="$1"
  local suffix="$2"
  [[ -n "$suffix" ]] || return 0
  cp -- "$file" "$file$suffix"
}
