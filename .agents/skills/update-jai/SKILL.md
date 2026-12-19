---
name: update-jai
description: Update this repo's examples, tools, and docs after a Jai compiler or standard library release.
---

1. Run `jai tools/check_jai_version.jai` from the repository root before edits.
   Record the README baseline, installed version, and installation root.
   If the compiler is older, stop and report both versions.
   If the check otherwise fails, report the error and stop.
   Never lower the baseline to match the installation.
2. If the versions match, check for a newer local installation or archive.
   If none exists and no same-version fixes are needed,
   report the matching versions and stop without moving any tag.
   Run the version check again with any newly selected compiler.
   Require it to pass and use that compiler for every remaining command.
3. Read its `<base>/CHANGELOG.txt` from the target release down to,
   but excluding, the baseline.
   Search tracked `*.jai` files, including comments and tools,
   for affected syntax, defaults, and APIs.
   Check replacements against the bundled
   `how_to/`, `examples/`, and `modules/`.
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
   Rerun `jai tools/check_jai_version.jai` and require an exact match.
   If any check still fails,
   report the gap and stop without committing or tagging.
7. Review the diff and commit the update in logical groups.
   Keep related examples and their documentation together.
   Exclude unrelated edits and generated files.
8. Tag the final verified commit of the update.
   Use the exact tag printed by the matching version check,
   e.g. `beta-0.3.003` for Jai beta 0.3.003.
   Compare existing `beta-*` tags by numeric version components.
   If a newer release is already tagged, stop without moving any tag.
   Run `git tag -f <tag> HEAD` to create or replace only this version's tag.
   Never move or delete an older tag.
   Verify that `git rev-parse refs/tags/<tag>` equals `git rev-parse HEAD`.
