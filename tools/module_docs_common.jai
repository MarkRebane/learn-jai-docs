/*
  module_docs_common.jai

  Shared by tools/generate_module_docs.jai and tools/verify_module_docs.jai.
  Both must agree on where the standard library lives, what the output
  directory is called, and which modules are importable; keeping that
  agreement in one file is the point of this file.

  #loaded, not #imported: a loaded file inherits the loader's imports, so
  each loader must #import Basic, Compiler, File, File_Utilities and String.

  Paths here are always forward-slashed, including on Windows. Every path
  this toolchain handles comes from compiler_get_base_path, #filepath or
  visit_files, and all three yield '/' on every platform; the generated .md
  text must also be identical across hosts. So never rely on String's
  PATH_SEPARATOR default.
 */

// The standard library of the compiler running this program. compiler_get_base_path
// returns the installation root (the directory holding bin/ and modules/), which is
// what makes this toolchain portable: nothing here names a host path.
MODULES_DIR    :: #run join(compiler_get_base_path(), "/modules");
MODULES_PREFIX :: #run join(MODULES_DIR, "/");

// The compiler sets the working directory to the source file's directory (tools/),
// so anchor repo paths to #filepath: the repo root is one level up.
DOCS_DIR         :: #run join(#filepath, "../modules/", version_directory_name(), "/");
DOCS_DIR_DISPLAY :: #run join("modules/", version_directory_name());   // For messages.
README_PATH      :: #run join(#filepath, "../modules/README.md");

// The host OS, lowercased: "linux", "windows", "macos".
os_name :: () -> string {
    return to_lower_copy(tprint("%", OS));
}

// Drop the build date and append the host OS, e.g. "beta-0.3.002-windows".
// Docs are host-specific: a different set of modules typechecks per platform,
// so the OS belongs in the directory name.
version_directory_name :: () -> string {
    s := compiler_get_version_info(null);
    comma := find_index_from_left(s, #char ",");
    if comma >= 0 s.count = comma;
    return join(replace(s, " ", "-"), "-", os_name());
}

// Module discovery: single .jai files, plus directories containing module.jai.
search_and_store_modules :: (modules: *[..] string) {
    visitor :: (info: *File_Visit_Info, modules: *[..] string) {
        if info.is_directory {
            entry := tprint("%/module.jai", info.full_name);
            if !file_exists(entry) return;
            array_add(modules, copy_string(info.short_name));
        } else {
            if starts_with(info.short_name, ".") return;
            if !ends_with(info.short_name, ".jai") return;
            array_add(modules, path_strip_extension(copy_string(info.short_name)));
        }
    }

    visit_files(
        dir_name=MODULES_DIR,
        recursive=false,
        user_data=modules,
        proc=visitor,
        visit_files=true,
        visit_directories=true
    );
}

strip_modules_prefix :: (path: string) -> string {
    if begins_with(path, MODULES_PREFIX) return advance(path, MODULES_PREFIX.count);
    return path;
}

// Lines of a text file, without line terminators: '\r' is stripped so checks
// behave the same on a CRLF checkout. Returns false if the file is unreadable.
read_lines :: (path: string) -> lines: [] string, ok: bool {
    contents, ok := read_entire_file(path);
    if !ok return .[], false;

    lines := split(contents, "\n");
    for * lines  it.* = trim_right(it.*, "\r");
    return lines, true;
}
