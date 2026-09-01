# learn-jai-docs

This repository teaches the Jai programming language to an LLM with terse, runnable examples.

Jai is unreleased, and no model holds it in its training data.
This repository carries examples of the language.
Each example compiles and asserts its own claims.
The tools in `tools/` generate the standard library reference from the compiler that you install.

## Requirements

Install a Jai compiler, and put it on the PATH.
The last verification used beta 0.2.030 on Linux.
No other software is necessary.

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
   If an assert fails, the example states a wrong claim about Jai.

4. Check the WebAssembly output.

       head -c4 bin/wasm/main.wasm      # \0asm

To run the WebAssembly program, serve the `bin/wasm/` directory, e.g. with `python3 -m http.server` on port 8000.
Then open the page in a browser.
A `file://` URL does not work, because the page must fetch `main.wasm`.
Jai emits WASM64, so you must turn on the Memory64 flag of the browser.

Each example except `wasm.jai` also compiles alone.

    jai language.jai && ./language

This command writes the executable to the repository root, not to `bin/`.

## Generate and verify the module reference

`modules/README.md` lists each standard library module.
It gives one sentence on the function of the module, and one sentence on when to use it.
The repository holds this file.
It does not hold the per-module signature files.
Those files belong to one compiler version and one host operating system.

1. Generate the signature files.

       jai tools/generate_module_docs.jai - modules

   The command takes approximately 30 seconds.
   It writes 131 files, e.g. `modules/beta-0.2.030-linux/Basic.md`.
   The directory name gives your compiler version and operating system.
   The generator keeps the directory of an earlier compiler version.
   Use those files to compare the API between two versions.
   The command then exits with a non-zero status.
   The cause is that 18 platform modules do not typecheck on one host, e.g. `Windows`, `d3d11` and `Metal`.
   The generator writes a stub for each of these modules, then continues.
   Look for the line `[generate_module_docs] done` in place of the exit status.

2. To generate one module only, name the module.

       jai tools/generate_module_docs.jai - Basic Math

3. Verify the result.

       jai tools/verify_module_docs.jai

   The command compares the generated files against the modules that you install.
   It confirms that `modules/README.md` names each module.
   It also checks a sample of the known API, e.g. `print` and `Vector3`.
   Each failure prints as a `FAIL:` line, and the command exits with status 1.

4. To generate and then verify in one step, add the `regen` argument.

       jai tools/verify_module_docs.jai - regen

   This command runs the generator as a child process.
   Therefore the non-zero status of the generator stays separate from the result of the checks.

## Contents

- `language.jai` teaches the core language as one integrated program.
  Read it first.
- `metaprogramming.jai` teaches compile-time execution, `#run`, `#insert`, macros and `for_expansion`.
- `build.jai` builds every example, and teaches the build system, e.g. workspaces and the compiler message loop.
- `conventions.jai` demonstrates the style conventions of the standard library.
- `wasm.jai` cross-compiles to WebAssembly.
- `findings.md` holds 237 mined conventions, as unreviewed staging for `conventions.jai`.
- `tools/` generates and verifies the module reference.
- `CLAUDE.md` gives the same instructions to an agent.
