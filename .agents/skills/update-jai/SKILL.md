---
name: update-jai
description: Update Learn Jai Docs examples, tools, module index, and release tag for a Jai compiler or standard library release.
---

1. Run `jai tools/update_jai.jai - inspect` before editing the README.
   Record the baseline, target version, installation root, and release notes.
   Never lower the baseline.
   If the driver no longer compiles, run `jai tools/check_jai_version.jai`.
   Use the installed compiler's changelog and examples to repair the driver,
   then repeat inspection before proceeding.
   Keep the driver independent of example code and compiler internals.
2. If versions match, check for a newer local installation or archive.
   If none exists and no same-version fixes are needed,
   report the match and stop without moving a tag.
   Repeat inspection with any newly selected compiler.
   Require a passing inspection and use that compiler throughout.
3. Search tracked Jai files, including comments and tools,
   for changed syntax, defaults, and APIs.
   Check replacements in the bundled `how_to/`, `examples/`, and `modules/`.
   Teach changes with terse runnable assertions even if old code compiles.
   Recheck affected conventions and `findings.md` citations.
   Preserve the original survey's provenance.
4. Run `jai tools/update_jai.jai - modules`.
   Review changed declarations and stubs.
   Update `modules/README.md` and fix any generation or index failures.
   Rerun the command after fixes and keep generated files untracked.
5. Update the README requirement to the target version.
   Run `jai tools/update_jai.jai - verify` and require an exact version match.
   Record only the hosts actually verified.
   If any check still fails, report the gap and stop before committing.
6. Review the diff and commit in logical groups.
   Keep examples with their documentation and exclude unrelated edits.
   Unless the user explicitly requests publication,
   run `jai tools/update_jai.jai - tag` on the final verified commit.
   Report the local tag and commit and stop.
7. Only when the user explicitly requests publication,
   run `jai tools/update_jai.jai - publish` from a clean `master`.
   It reruns verification, tags locally, pushes `master` and the matching tag
   atomically to `origin`, and checks both remote refs.
   Report the confirmed remote tag and commit.
   On failure, distinguish local tagging from confirmed publication.
   Check the remote refs before retrying and never bypass the tag lease.
