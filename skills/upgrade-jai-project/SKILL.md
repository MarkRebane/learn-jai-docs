---
name: upgrade-jai-project
description: Migrate an existing Jai project to a newer compiler and standard library using the matching Learn Jai Docs release. Use update-jai to maintain Learn Jai Docs itself.
---

Work in the consuming project.
Use [Learn Jai Docs](https://github.com/MarkRebane/learn-jai-docs)
as a read-only reference.
Keep the project's own build, test, commit, and release conventions.

## Establish the versions

Find the project's current compiler requirement in its build, CI, or README.
Identify the target from the request and the installed compiler.
If needed, run this temporary Jai file with the selected compiler.

```jai
#import "Basic";
#import "Compiler";

#run {
    set_build_options_dc({do_output=false});
    print("%\n%\n", compiler_get_version_info(null), compiler_get_base_path());
}
```

Compare major, minor, and micro numerically.
If the compiler predates the requirement or differs from the requested target,
locate the correct installation before editing.
Use it throughout.
If the baseline is unknown, say so and avoid claiming a complete release diff.

## Find changes that affect this project

Read the target installation's `CHANGELOG.txt` back to the project baseline,
excluding the baseline itself.

Learn Jai Docs tags can move when the docs change for the same compiler.
In the docs checkout, resolve each distinct baseline and target tag
(e.g. `beta-0.3.003`) directly from upstream, even if it exists locally.
Use the repository URL to avoid a fork's `origin` and local fetch mappings.

    git -C <docs> fetch --no-tags --no-prune https://github.com/MarkRebane/learn-jai-docs.git refs/tags/<tag>
    git -C <docs> rev-parse --verify "FETCH_HEAD^{commit}"

Run the second command only if the fetch succeeded.
Save the full commit ID before the next fetch replaces `FETCH_HEAD`.
If upstream is unreachable, use a local tag only as an unverified fallback.
Resolve it with `git -C <docs> rev-parse --verify "refs/tags/<tag>^{commit}"`
and warn that the docs may be stale.
If upstream lacks the target tag, look for a revision whose README matches
the target compiler and identify it as a fallback.

Inspect the saved commits without switching branches.
Only compare revisions when both are available.

    git -C <docs> show <target-commit>:README.md
    git -C <docs> diff <baseline-commit> <target-commit> -- language.jai build.jai
    git -C <docs> diff <baseline-commit> <target-commit> -- metaprogramming.jai wasm.jai

Resolve gaps against the target compiler's bundled `how_to/` and `examples/`.
Check imported APIs in its `modules/` directory.
Generated Learn Jai Docs signatures are local to a compiler version and host.

## Migrate and verify

Search the project's sources, build scripts, tools, and generators
for affected syntax, APIs, and defaults.
Check behavior even where calls still compile.
For example, a changed logging default can duplicate error messages.
Update generator inputs and regenerate outputs with the project's commands.
Add focused regression checks for affected behavior.

Run the project's own builds and tests with the selected compiler.
Update version pins, CI, and documentation consistently.
Report the baseline, target, behavioral changes, and verification gaps.
Include each docs tag, the full commit ID used, and any fallback or missing revision.
Leave Learn Jai Docs and its release tags untouched.
