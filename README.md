# Learn Jai

[language.jai](language.jai) teaches the core language in one runnable program.
Comments explain the syntax and assertions check the behavior.
If you use a coding agent, give it `language.jai` and the example you need.

## Run the first example

Use Jai **beta 0.3.003** with its matching standard library.
Put `jai` on your `PATH` and run this from the repository root.

    jai language.jai -output_path .build +Autorun

`+Autorun` runs the program after compilation.
If all assertions pass, it prints `language: OK`.

On Linux, use `jai-linux` if that's your compiler's name.
Windows builds need the Windows SDK and Visual C++ libraries.
See the compiler's `README.txt` for platform requirements.

## Find an example

- [Metaprogramming](metaprogramming.jai) covers `#run`, `#insert`, and macros.
- [Conventions](conventions.jai) shows how the standard library uses Jai.
- [Build system](build.jai) creates workspaces and generates code.
- [WebAssembly](wasm.jai) sends output to a browser.

## Look up a module

Browse the [module index](modules/README.md) to see when to use each module.
Generate and check API signatures once per compiler version and OS.

    jai tools/update_jai.jai - modules

Open the generated file for the module you need,
e.g. `modules/beta-0.3.003-linux/Basic.md`.

## Check your changes

After generating the module reference, check your edits with one command.

    jai tools/update_jai.jai - verify

It runs the debug, release, and standalone examples
and checks WASM headers, module docs, and whitespace in the Git diff.
The full build needs the compiler's `examples/wasm/` directory.
Verified on Windows and Ubuntu Linux under WSL.

<details>
<summary>Build all examples and run WebAssembly</summary>

Run `jai build.jai` for debug or `jai build.jai - release` for release.
The native programs go in `bin/`.
Serve `bin/wasm/` over HTTP with Python 3.

    python3 -m http.server 8000 --bind 127.0.0.1 --directory bin/wasm

Open [the local page](http://127.0.0.1:8000/)
in a browser with WebAssembly Memory64 support.
You should see two messages, the second in red.

</details>

<details>
<summary>Update Jai in this repository or another project</summary>

Follow [update-jai](.agents/skills/update-jai/SKILL.md) for this repo.
Start with `jai tools/update_jai.jai - inspect` before editing the version.
After verification and commits, `jai tools/update_jai.jai - tag`
creates or replaces the matching local release tag.

To publish from a clean `master`, run

    jai tools/update_jai.jai - publish

This requires Git write access to `origin`.
The command checks for newer local or remote releases,
reruns verification, and creates or updates the local tag.
You can skip the separate `tag` step.
It pushes `master` and only the matching tag together,
then checks both on `origin`.
If both already match, it skips the push.

For same-version fixes, the published tag moves forward with `master`.
The command refuses to replace a tag outside the verified commit's history
or one that changed since the remote check.
If the push fails, the local tag may already have moved.
Check `origin` before retrying.
You can still use GitHub Desktop for everyday branch pushes.

For another project, copy the
[upgrade-jai-project skill](skills/upgrade-jai-project/SKILL.md)
to `.agents/skills/upgrade-jai-project/SKILL.md` in that repo.
For Claude Code, use `.claude/skills/upgrade-jai-project/SKILL.md`.
Invoke the skill there with the target Jai version.

</details>
