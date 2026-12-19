# learn-jai-docs

These runnable examples teach Jai to language models.
Start with [language.jai](language.jai).
The tools generate the standard library reference from your Jai installation.

## Requirements

Use Jai **beta 0.3.003**
with its matching `modules/` and `examples/wasm/` directories.
Put `jai` on your `PATH`.
The latest verification used Windows and Ubuntu Linux under WSL.
See the compiler's `README.txt` for platform prerequisites.
On Windows, the native build needs the Windows SDK and Visual C++ libraries.

## Verify a checkout

Run these commands from the repository root with Git on your `PATH`.
Use the same commands on Windows and Linux.
On Linux, substitute `jai-linux` if that is the name of your compiler.

    jai tools/update_jai.jai - modules
    jai tools/update_jai.jai - verify

Run `modules` once per compiler version and host,
or whenever the generator or standard library changes.
Run `verify` after edits.
It builds debug and release, runs all four programs in each mode,
checks both WASM headers, and builds and runs the three standalone examples.
It also checks the module reference and runs `git diff --check HEAD`.
The first failure stops verification and returns a nonzero status.

## Update Learn Jai Docs for a compiler release

The [update-jai skill](.agents/skills/update-jai/SKILL.md)
guides the review between commands.
Each command checks the README minimum and uses the invoking compiler
for all child builds.

1. Run `jai tools/update_jai.jai - inspect` before changing the requirement.
   It reports the compiler, installation root, and README version.
   It shows the changelog entries since that version
   and locates the newest earlier module reference for this host.
   Review affected examples, tools, and conventions.
2. Run `jai tools/update_jai.jai - modules`.
   It regenerates and verifies the module reference.
   When a previous reference exists, it reports added and removed modules,
   stub transitions, changed declarations, and procedure signature differences.
   Update the module index and rerun the command if verification fails.
3. Update the README requirement and run `jai tools/update_jai.jai - verify`.
   Confirm the compiler matches the requirement exactly.
   Commit the verified changes in logical groups.
4. Run `jai tools/update_jai.jai - tag` from a clean checkout.
   It creates or replaces only the matching local tag, e.g. `beta-0.3.003`,
   and checks that it points to the final commit.
   It refuses a version mismatch or a newer local release tag.
   It never pushes.

If a compiler change breaks the driver,
use `jai tools/check_jai_version.jai` to check the version independently.
The driver runs the builds and module tools as separate processes,
so changes to their syntax need not block inspection.

## Upgrade another Jai project

Copy [the upgrade-jai-project skill](skills/upgrade-jai-project/SKILL.md)
to `.agents/skills/upgrade-jai-project/SKILL.md` in the consuming repository.
For Claude Code, use `.claude/skills/upgrade-jai-project/SKILL.md`.
Invoke `upgrade-jai-project` there with the target compiler version.
It uses the matching Learn Jai Docs release as a reference
and follows that project's build and test instructions.

## Build and run the examples

1. Change to the repository root.

2. Build every example.

       jai build.jai

   This command writes four programs to `bin/`.
   It also cross-compiles `wasm.jai` to WebAssembly.

3. Run each program.

       ./bin/language
       ./bin/metaprogramming
       ./bin/target
       ./bin/conventions

   Each program prints `<name>: OK`, then exits with status 0.
   To test the optimized build,
   run `jai build.jai - release` and repeat this step.

4. Check the WebAssembly output.

   The first four bytes of `bin/wasm/main.wasm` must be `00 61 73 6d`.

       head -c4 bin/wasm/main.wasm | od -An -tx1                 # Unix
       Format-Hex -Path bin/wasm/main.wasm -Count 4              # PowerShell 7

To run the WebAssembly program, serve `bin/wasm/` over HTTP.
With Python 3, run this from the repository root.

    python3 -m http.server 8000 --bind 127.0.0.1 --directory bin/wasm

Open [the local page](http://127.0.0.1:8000/)
in a browser with WebAssembly Memory64 support.
The page fetches `main.wasm`, so opening `index.html` via `file://` fails.
The console logs `numbers: [10, 20, 30]`,
and the page shows two messages, the second in red.

`language.jai`, `metaprogramming.jai`, and `conventions.jai` also compile alone.

    jai language.jai && ./language

This command writes the executable to the repository root, not to `bin/`.

## Generate and verify the module reference

[The module index](modules/README.md) lists each module and when to use it.
Git ignores the generated signatures
because they depend on the compiler version and host OS.

1. Generate the signature files.

       jai tools/generate_module_docs.jai - modules

   It writes one file per module, e.g. `modules/beta-0.3.003-linux/Basic.md`.
   The directory name gives your compiler version and operating system.
   The generator keeps the directory of an earlier compiler version.
   Use those files to compare the API between two versions.
   The command exits with a non-zero status
   when a module fails to typecheck on the host.
   The generator writes a stub for each of these modules, then continues.
   Look for the line `[generate_module_docs] done` in place of the exit status.

2. To update selected modules, name them.

       jai tools/generate_module_docs.jai - Basic Math

3. Verify the result.

       jai tools/verify_module_docs.jai

   The command compares the generated files
   against the modules that you install.
   It confirms that `modules/README.md` names each module.
   It also checks a sample of the known API, e.g. `print` and `Vector3`.
   A failed check prints a `FAIL:` line
   and makes the command exit with a nonzero status.

4. To generate and then verify in one step, add the `regen` argument.

       jai tools/verify_module_docs.jai - regen

   This command runs the generator as a child process.
   Therefore the non-zero status of the generator
   stays separate from the result of the checks.

## Contents

- `language.jai` teaches the core language as one integrated program.
  Read it first.
- `metaprogramming.jai` teaches compile-time execution,
  `#run`, `#insert`, macros and `for_expansion`.
- `build.jai` builds every example,
  and teaches the build system, e.g. workspaces and the compiler message loop.
- `conventions.jai` demonstrates the style conventions of the standard library.
- `wasm.jai` cross-compiles to WebAssembly.
- `findings.md` holds 237 mined conventions,
  as unreviewed staging for `conventions.jai`.
- `tools/` checks compiler releases, examples, and the module reference.
- `AGENTS.md` gives project instructions to coding agents.
