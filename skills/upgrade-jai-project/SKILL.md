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
Use the matching Learn Jai Docs tag, e.g. `beta-0.3.003`.
In a local checkout, inspect files without switching branches.

    git -C <docs> show <target-tag>:README.md
    git -C <docs> diff <old-tag> <target-tag> -- language.jai build.jai
    git -C <docs> diff <old-tag> <target-tag> -- metaprogramming.jai wasm.jai

Use the diffs when both tags exist.
If the target tag is absent, check the docs README for a matching revision.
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
Leave Learn Jai Docs and its release tags untouched.
