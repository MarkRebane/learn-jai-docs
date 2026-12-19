---
name: update-jai
description: Update this repo's examples, tools, and docs after a Jai compiler or standard library release.
---

1. Take the baseline from Requirements in `README.md`.
   Run a temporary Jai `#run` probe with `jai` on PATH.
   Print `compiler_get_version_info(null)` and `compiler_get_base_path()`
   to identify the release and installation root.
2. If PATH is behind or matches the baseline,
   check for a newer local installation or archive.
   If none exists, report the versions and stop.
   Use the selected compiler for every command.
3. Read its `<base>/CHANGELOG.txt` from the target release down to,
   but excluding, the baseline.
   Search tracked `*.jai` files, including comments and tools,
   for affected syntax, defaults, and APIs.
   Check replacements against the bundled `how_to/`, `examples/`, and `modules/`.
   Teach them with terse runnable assertions even when old code still compiles.
4. Recheck affected conventions and `findings.md` citations.
   Preserve the original survey's provenance.
5. Run `jai tools/verify_module_docs.jai - regen`.
   Compare signatures and stubs with the previous release on the same OS
   if available.
   Update `modules/README.md`.
   Keep generated files untracked.
6. Follow the README checks for debug, release, standalone examples, and WASM.
   Rerun `jai tools/verify_module_docs.jai`.
   Update the README requirements and verified host.
   Report any verification gaps.
