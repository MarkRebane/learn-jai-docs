# Project

## Scope

Terse, example-based instructions for the Jai programming language. Jai is unreleased, so LLMs aren't trained on it; this project teaches the model in as little context as possible.

## Directory Structure

- `language.jai` <- Core language as one integrated, runnable program; comments teach.
- `build.jai` <- Build system: workspaces, options, message loop, code generation.
- `metaprogramming.jai` <- Compile-time execution: #run, #insert, macros, for_expansion.
- `conventions.jai` <- Observed stdlib style conventions, runnable; comments teach, code exemplifies.
- `findings.md` <- Full deduped record of mined conventions; review staging for `conventions.jai`.
- `wasm.jai` <- Cross-compilation to WebAssembly; built by build.jai into a servable bin/wasm/.
- `modules/README.md` <- Table of all standard library modules: one sentence on what each does, one on when to use it.
- `modules/<version>-<os>/*.md` <- One file per module: exported function signatures with documentation, for cheap lookup. Generated, not committed; directory named after the compiler version and host OS (e.g. `modules/beta-0.2.030-linux/`), because a different set of modules typechecks per platform.
- `tools/generate_module_docs.jai` <- Generates `modules/<version>-<os>/*.md`: `jai tools/generate_module_docs.jai - modules` (or `- <Name>` for one module).
- `tools/verify_module_docs.jai` <- Checks `modules/` consistency; `- regen` regenerates first.
- `tools/module_docs_common.jai` <- Loaded by both tools: standard-library path, output directory name, module discovery.

## Verification

Every example file must compile and pass its asserts. `build.jai` builds them all into `bin/`:

- `jai build.jai && ./bin/language && ./bin/metaprogramming && ./bin/target && ./bin/conventions`
- `head -c4 bin/wasm/main.wasm` is `\0asm` (WASM runs only in a browser; serve bin/wasm/).

Each example except wasm.jai also compiles standalone, e.g. `jai language.jai`.

Module docs must pass `jai tools/verify_module_docs.jai`. After a fresh clone or compiler upgrade, run it with `- regen`; old version directories stay on disk for diffing.

# Jai runtime

- `jai` <- Compiler command
- `<base>/modules` <- Standard library
- `<base>/how_to` <- Tutorials
- `<base>/examples` <- Example programs

`<base>` is the installation root, which differs per machine (`/opt/jai` in the dev
container). Code must derive it from `compiler_get_base_path()`, never hardcode it;
to find it in a shell, run `command -v jai` and strip the trailing `/bin/jai`.

# Communication style

Always apply Strunk & White's principle "Omit needless words."
