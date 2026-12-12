#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/clean"
cat > "$TMP_DIR/clean/notebook.ipynb" <<'JSON'
{
 "cells": [
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "print('clean')\n"
   ]
  }
 ],
 "metadata": {},
 "nbformat": 4,
 "nbformat_minor": 5
}
JSON

"$ROOT_DIR/bin/nb-clean" --check --config "$ROOT_DIR/config/cleanup.yml" "$TMP_DIR/clean" >/dev/null
printf 'clean check test passed\n'
