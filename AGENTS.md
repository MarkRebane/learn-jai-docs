# Project

## Scope

Terse, example-based instructions for the Jai programming language.
Jai is unreleased, so LLMs aren't trained on it;
this project teaches the model in as little context as possible.

## Directory Structure

- `language.jai` <- Core language as one integrated, runnable program;
  comments teach.
- `build.jai` <- Build system:
  workspaces, options, message loop, code generation.
- `metaprogramming.jai` <- Compile-time execution:
  #run, #insert, macros, for_expansion.
- `conventions.jai` <- Observed stdlib style conventions, runnable;
  comments teach, code exemplifies.
- `findings.md` <- Full deduped record of mined conventions;
  review staging for `conventions.jai`.
- `wasm.jai` <- Cross-compilation to WebAssembly;
  built by build.jai into a servable bin/wasm/.
- `modules/README.md` <- Table of all standard library modules:
  one sentence on what each does, one on when to use it.
- `modules/<version>-<os>/*.md` <- One file per module:
  exported function signatures with documentation, for cheap lookup.
  Generated, not committed.
  The directory name gives the compiler version and host OS,
  e.g. `modules/beta-0.3.003-linux/`,
  because a different set of modules typechecks per platform.
- `tools/update_jai.jai` <- Release inspection, module comparison,
  verification, and local tagging.
  Keep it simple enough to run before updating examples for a new compiler.
- `tools/check_jai_version.jai` <- Standalone compiler check.
  It shares `tools/jai_version.jai` with the update driver.
- `tools/generate_module_docs.jai` <- Generates `modules/<version>-<os>/*.md`,
  all modules or named ones.
- `tools/verify_module_docs.jai` <- Checks `modules/` consistency;
  regenerates first on request.
- `tools/module_docs_common.jai` <- Shared by the driver and module tools:
  standard library path, output directory name, module discovery.

## Verification

Run `jai tools/update_jai.jai - verify` before calling a change done.
Every example must compile and pass its asserts.
The WASM headers and module docs must pass verification.
See README.md for setup and individual checks.
Change a command in README.md, not here.

# Jai runtime

- `jai` <- Compiler command
- `<base>/modules` <- Standard library
- `<base>/how_to` <- Tutorials
- `<base>/examples` <- Example programs

`<base>` is the installation root,
and it differs per machine, e.g. `/opt/jai` in the dev container.
Code must derive it from `compiler_get_base_path()`, never hardcode it.
To find it in a shell, run `command -v jai` and strip the trailing `/bin/jai`.

# Communication style

Always apply Strunk & White's principle "Omit needless words."
Use SemBr for all `.md` and other supported text files, never for `.jai` files.
