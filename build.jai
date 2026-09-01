// Jai build system: a build program is ordinary Jai run at compile time by #run.
// It creates workspaces (separate compilation environments), sets their options,
// adds source, and observes/edits the target program through compiler messages.
// It also builds the siblings language.jai and metaprogramming.jai (exes in bin/) and
// cross-compiles wasm.jai to WebAssembly (bin/wasm/, servable in a browser).
// Verify: jai build.jai && ./bin/target && ./bin/language && ./bin/metaprogramming && ./bin/conventions
//         jai build.jai - verbose release    (arguments after '-' go to the build program)
// Core language: see language.jai. In-program metaprogramming: see metaprogramming.jai.

#run build();

// The target program, as a #string heredoc; real projects use files (add_build_file).
TARGET_TEXT :: #string END_TARGET
#import "Basic";

Widget :: struct { x: float; }
Button :: struct { #as using base: Widget; }
Slider :: struct { #as using base: Widget; }

report :: () {
    print("[target compile time] @RunWhenReady hook ran inside the target workspace.\n");
} @RunWhenReady

#placeholder WIDGET_TYPE_NAMES;     // Declares that the metaprogram will supply this name.

main :: () {
    assert(WIDGET_TYPE_NAMES.count == 2 && WIDGET_TYPE_NAMES[0] == "Button");
    print("target: OK\n");
}
END_TARGET

build :: () {
    // Command line: `jai build.jai - a b` passes a, b to the build program.
    verbose, release := false, false;
    for get_build_options().compile_time_command_line {
        if it == {
            case "verbose"; verbose = true;
            case "release"; release = true;
            case; compiler_report(tprint("Unknown argument '%'. Valid: verbose, release.\n", it));
        }
    }

    // Output directory, anchored to this file (#filepath = this file's directory, with
    // trailing slash). The compiler sets CWD to the source dir, but anchoring is safer.
    bin_dir := tprint("%bin", #filepath);
    make_directory_if_it_does_not_exist(bin_dir);

    w := compiler_create_workspace("Target");

    // Options must be set before any source is added.
    options := get_build_options(w);
    copy_commonly_propagated_fields(get_build_options(), *options);  // Forward flags given to `jai`.
    options.output_executable_name = "target";
    options.output_path = bin_dir;
    set_optimization(*options, ifx release then Optimization_Type.OPTIMIZED else .DEBUG);
    set_build_options(options, w);

    // Intercept compiler messages for the workspace. Passing .SKIP_EXPRESSIONS_WITHOUT_NOTES
    // as a second argument reduces traffic when only notes matter.
    compiler_begin_intercept(w);
    add_build_string(TARGET_TEXT, w);

    hooks: [..] string;             // Procedures noted @RunWhenReady.
    widget_names: [..] string;      // Structs subclassing Widget.
    generated := false;

    while true {
        message := compiler_wait_for_message();
        if message.kind == {
            case .FILE;   if verbose print("[build] file %\n", (cast(*Message_File) message).fully_pathed_filename);
            case .IMPORT; if verbose print("[build] import %\n", (cast(*Message_Import) message).module_name);

            case .TYPECHECKED;
                // Sent as code passes typechecking; expressions carry full syntax trees.
                typechecked := cast(*Message_Typechecked) message;
                for tc: typechecked.procedure_headers {
                    header := tc.expression;
                    for note: header.notes if note.text == "RunWhenReady" array_add(*hooks, header.name);

                    // Custom checks: a metaprogram can fail the build on any policy.
                    if header.name == "untested_shipping_code" compiler_report("Naughty procedure name.");
                }
                for typechecked.structs {
                    // is_subclass_of follows #as using chains; excludes the base itself.
                    if is_subclass_of(it.expression.defined_type, "Widget")
                        array_add(*widget_names, it.expression.defined_type.name);
                }

            case .PHASE;
                phase := cast(*Message_Phase) message;
                // TYPECHECKED_ALL_WE_CAN: typechecking stalled (here: on the missing
                // WIDGET_TYPE_NAMES) — the moment to inject generated code.
                if phase.phase == .TYPECHECKED_ALL_WE_CAN {
                    for hooks add_build_string(tprint("#run %();", it), w);  // Hooks run in the TARGET workspace.
                    array_reset(*hooks);            // Added code retriggers this phase; avoid duplicates.

                    if !generated {
                        generated = true;
                        quick_sort(widget_names, compare_strings);   // Message order varies; sort for reproducibility.
                        add_build_string(tprint("WIDGET_TYPE_NAMES :: string.[\"%\"];", join(..widget_names, "\", \"")), w);
                    }
                }
                if phase.phase == .POST_WRITE_EXECUTABLE assert(!phase.executable_write_failed);

            case .ERROR;    break;  // The target failed to compile; stop listening.
            case .COMPLETE; break;
        }
    }
    compiler_end_intercept(w);

    // Plain workspaces: without compiler_begin_intercept, a workspace compiles to
    // completion on its own — the message loop above exists only to observe/edit a build.
    // add_build_file compiles a file from disk; add_build_string, in-memory text.
    // Nested procs see no outer locals, so state comes in as parameters.
    build_plain :: (workspace_name: string, exe: string, bin_dir: string, release: bool) {
        pw := compiler_create_workspace(workspace_name);
        po := get_build_options(pw);
        copy_commonly_propagated_fields(get_build_options(), *po);
        po.output_executable_name = exe;
        po.output_path = bin_dir;
        set_optimization(*po, ifx release then Optimization_Type.OPTIMIZED else .DEBUG);
        set_build_options(po, pw);
        add_build_file(tprint("%1%2.jai", #filepath, exe), pw);
    }
    build_plain("Language", "language", bin_dir, release);
    build_plain("Metaprogramming", "metaprogramming", bin_dir, release);  // Its compile-time prints appear during this build.
    build_plain("Conventions", "conventions", bin_dir, release);

    // Cross-compilation: same build program, different target per workspace.
    // wasm.jai -> bin/wasm/main.wasm; serve bin/wasm/ to run it (see wasm.jai header).
    // Ships walloc.o, override modules, JS glue. compiler_get_base_path() returns the
    // installation root of the compiler running this build, so the path follows the
    // machine instead of being hardcoded.
    wasm_example := tprint("%/examples/wasm", compiler_get_base_path());
    wasm_dir := tprint("%/wasm", bin_dir);
    make_directory_if_it_does_not_exist(wasm_dir);

    ww := compiler_create_workspace("Wasm");
    wo := get_build_options(ww);
    copy_commonly_propagated_fields(get_build_options(), *wo);
    wo.output_type          = .EXECUTABLE;
    wo.backend              = .LLVM;    // WASM needs the LLVM backend.
    wo.os_target            = .WASM;    // Jai emits WASM64 (browser Memory64 flag required).
    wo.cpu_target           = .CUSTOM;
    wo.emit_debug_info      = .DWARF;
    wo.backtrace_on_crash   = .OFF;     // The crash handler doesn't support WASM.
    wo.output_path            = wasm_dir;
    wo.output_executable_name = "main"; // index.html fetches main.wasm.
    wo.llvm_options.target_system_features = "+bulk-memory";  // memcpy/memset -> memory.copy/fill.
    wo.llvm_options.enable_split_modules   = false;
    wo.llvm_options.function_sections      = true;  // Avoids "section already has a defining function".
    // Stack placement/size, plus walloc.o: a tiny allocator over WASM linear memory.
    wo.additional_linker_arguments = .["--stack-first", "-z", "stack-size=24576",
                                       tprint("%/walloc.o", wasm_example)];
    // Prepend an import path so target-specific modules override the standard ones.
    wasm_imports: [..] string;
    array_add(*wasm_imports, tprint("%/modules", wasm_example));
    for wo.import_path array_add(*wasm_imports, it);
    wo.import_path = wasm_imports;
    set_build_options(wo, ww);
    // No libc on WASM, so no malloc: remap every import of Default_Allocator to Walloc.
    remap_import(ww, "*", "Default_Allocator", "Walloc");
    add_build_file(tprint("%wasm.jai", #filepath), ww);

    // Make bin/wasm/ servable. runtime.js provides the env imports the module needs
    // (wasm_write_string, wasm_debug_break, wasm_log_dom).
    for string.["index.html", "runtime.js"] {
        path := tprint("%/public/%", wasm_example, it);
        data, ok := read_entire_file(path);
        assert(ok, "Could not read %. Is examples/wasm present in this Jai installation?", path);
        write_entire_file(tprint("%/%", wasm_dir, it), data);
    }

    // The build program itself should produce no executable.
    set_build_options_dc(.{do_output=false});
    // Plain `jai file.jai` is itself driven by a replaceable metaprogram:
    // modules/Default_Metaprogram.jai; substitute yours with `jai --- meta My_Metaprogram`.
}

#import "Basic";
#import "Compiler";
#import "File";     // make_directory_if_it_does_not_exist.
#import "String";   // join, compare_strings.
#import "Sort";     // quick_sort.
