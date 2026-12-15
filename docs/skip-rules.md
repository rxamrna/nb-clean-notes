# Skip directory policy

`skip_dirs` is matched by directory name while `bin/nb-clean` walks the target tree. The default list excludes `.git`, `.ipynb_checkpoints`, and `node_modules` so archived notebooks do not pull in VCS metadata, editor checkpoints, or installed packages.

The matching is intentionally shallow: a directory named `build` is skipped wherever it appears, but a file whose name merely contains `build` is still inspected. To narrow a scan, pass a more specific PATH rather than adding broad patterns to the policy.

The list is read from `config/cleanup.yml`; an empty list disables skipping. This is useful when a notebook lives inside a directory whose name collides with a default skip entry. The walk still follows symlinked directories only when the operating system exposes them as directories to `os.walk`.
