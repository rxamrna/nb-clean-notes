#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

write_notebook() {
  local path="$1"
  mkdir -p "$(dirname -- "$path")"
  cat > "$path" <<'JSON'
{
 "cells": [
  {
   "cell_type": "code",
   "execution_count": 4,
   "metadata": {},
   "outputs": [
    {
     "name": "stdout",
     "output_type": "stream",
     "text": [
      "hello\n"
     ]
    }
   ],
   "source": [
    "print('hello')\n"
   ]
  }
 ],
 "metadata": {},
 "nbformat": 4,
 "nbformat_minor": 5
}
JSON
}

test_dry_run_leaves_file() {
  local nb="$TMP_DIR/dry/notebook.ipynb"
  write_notebook "$nb"
  local before
  before="$(cksum "$nb")"
  "$ROOT_DIR/bin/nb-clean" --config "$ROOT_DIR/config/cleanup.yml" "$TMP_DIR/dry" >/dev/null
  [[ "$(cksum "$nb")" == "$before" ]]
  grep -q '"execution_count": 4' "$nb"
}

test_write_strips_outputs() {
  local nb="$TMP_DIR/write/notebook.ipynb"
  write_notebook "$nb"
  "$ROOT_DIR/bin/nb-clean" --write --config "$ROOT_DIR/config/cleanup.yml" "$TMP_DIR/write" >/dev/null
  grep -q '"outputs": \[\]' "$nb"
  grep -q '"execution_count": null' "$nb"
  [[ -f "$nb.bak" ]]
}

test_check_mode_reports_change() {
  local nb="$TMP_DIR/check/notebook.ipynb"
  write_notebook "$nb"
  if "$ROOT_DIR/bin/nb-clean" --check --config "$ROOT_DIR/config/cleanup.yml" "$TMP_DIR/check" >/dev/null; then
    echo "check mode should fail on dirty notebook" >&2
    return 1
  fi
}

test_dry_run_leaves_file
test_write_strips_outputs
test_check_mode_reports_change
printf 'notebook cleanup tests passed\n'
