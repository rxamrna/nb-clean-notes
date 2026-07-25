# nb-clean-notes

Notebook Cleanup is a small policy-driven cleaner for Jupyter notebooks. It removes stored cell outputs and execution counts before a notebook is committed or archived, while leaving markdown, source, and notebook-level metadata intact.

## Behavior

- `bin/nb-clean` is the entry point; it loads `config/cleanup.yml` and walks a target directory.
- The default mode is a dry run: changed notebook paths are printed, but files are not rewritten.
- `--write` rewrites notebooks after copying each original to a `.bak` file.
- `--check` exits non-zero when any notebook would change, which suits pre-commit checks.
- `skip_dirs` excludes VCS metadata, checkpoint folders, and dependency trees from the walk.
- The helper preserves notebook metadata and only clears code-cell `outputs` and `execution_count`.

## Usage

```sh
bin/nb-clean .
bin/nb-clean --check notebooks/
bin/nb-clean --write --quiet notebooks/
```

The YAML policy is intentionally small:

```yaml
extensions:
  - .ipynb
skip_dirs:
  - .git
  - .ipynb_checkpoints
strip:
  - outputs
  - execution_count
backup_suffix: .bak
```

## Notes and limits

The parser handles the simple block-style YAML used by the bundled policy; nested mappings and anchors are out of scope. Rewrites normalize notebook JSON to one-space indentation. Backups are written beside the original file and are not pruned automatically. The tool requires `python3` for JSON handling but installs nothing.

## Tests

```sh
bash tests/test_cleanup.sh
```
