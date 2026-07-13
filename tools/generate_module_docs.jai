/*
  generate_module_docs.jai

  Metaprogram that generates Markdown API docs (modules/<version>/<Name>.md,
  e.g. modules/beta-0.2.030/Basic.md) for Jai standard-library modules, plus
  tools/harvest.txt scratch material. The per-version directory is a build
  artifact, not committed; keeping old directories around lets you diff
  across compiler upgrades.

  Usage (from the repo root):

      jai tools/generate_module_docs.jai - Basic          # one module
      jai tools/generate_module_docs.jai - Basic Math     # several modules
      jai tools/generate_module_docs.jai - modules        # all modules

  Adapted from /opt/jai/examples/module_info.jai.
 */

#import "Basic";
#import "Compiler";
#import "File";
#import "File_Utilities";
#import "String";
#import "Sort";
#import "Hash_Table";
#import "Program_Print";

MODULES_DIR    :: "/opt/jai/modules";
MODULES_PREFIX :: "/opt/jai/modules/";

// The compiler sets the working directory to this file's directory (tools/),
// so anchor output paths to #filepath: the repo root is one level up.
OUTPUT_DIR   :: #run join(#filepath, "../modules/", version_directory_name(), "/");
HARVEST_PATH :: #run join(#filepath, "harvest.txt");

// "beta 0.2.030, built on 2 July 2026" -> "beta-0.2.030".
// tools/verify_module_docs.sh derives the same name from `jai -version`.
version_directory_name :: () -> string {
    s := compiler_get_version_info(null);
    comma := find_index_from_left(s, #char ",");
    if comma >= 0 s.count = comma;
    return replace(s, " ", "-");
}

WORKSPACE_BATCH :: 5;  // Number of workspaces to process at once.

// Modules we never attempt to import.
HARD_SKIP :: string.["Preload", "Runtime_Support"];

Status :: enum u8 {
    OK;
    FAILED;
    SKIPPED;
}

Scope_Range :: struct {
    first: s32;  // 1-based line numbers, inclusive.
    last:  s32;
}

Module_File :: struct {
    name:          string;       // Fully pathed.
    lines:         [] string;    // Raw source lines.
    line_comments: [] string;    // Per line: the trimmed "//..."-text if the line is a comment line, else "".
    hidden_ranges: [..] Scope_Range;  // Lines under #scope_module / #scope_file.
}

Decl_Info :: struct {
    name:     string;
    filename: string;  // Fully pathed.
    line:     s32;     // decl.l0
    decl:     *Code_Declaration;
}

Summary :: struct {
    module_name:  string;
    status:       Status;
    entry_file:   string;        // module.jai or <Name>.jai, fully pathed. May be "".
    header_lines: [..] string;   // Harvested top-of-file comment, raw trimmed lines.
    module_parameters: string;   // Verbatim (whitespace-collapsed) #module_parameters(...); line, or "".

    files: [..] Module_File;
    decls: [..] Decl_Info;

    n_types, n_constants, n_procedures, n_variables: int;
}

modules   : [..] string;
summaries : [..] *Summary;

build_options : Build_Options;

main :: () {
    // The compiler API is only available at compile time.
    #if #run (get_current_workspace() == 0) {
        print("This program is only meant to be run at compile-time.\n");
        return;
    }

    build_options = get_build_options();
    set_build_options_dc(.{do_output=false});

    print_procedure_bodies = false;  // Program_Print: emit procedure headers only.

    args := build_options.compile_time_command_line;
    if args.count == 0 {
        print("Usage: jai tools/generate_module_docs.jai - <Module_Name> ... | modules\n");
        return;
    }

    all := false;
    for args {
        if it == "modules" all = true;
        else               array_add(*modules, it);
    }

    if all {
        modules.count = 0;
        search_and_store_modules(*modules);
    }

    if !modules.count return;

    // Separate hard-skipped modules from the ones we attempt to import.
    to_process: [..] string;
    for modules {
        if array_find(HARD_SKIP, it) {
            doc := New(Summary);
            doc.module_name = it;
            doc.status      = .SKIPPED;
            doc.entry_file  = find_entry_file(it);
            finalize_module(doc);
            array_add(*summaries, doc);
        } else {
            array_add(*to_process, it);
        }
    }

    // Process modules, each in its own workspace, in batches.
    offset := 0;
    while offset < to_process.count {
        count := min(WORKSPACE_BATCH, to_process.count - offset);
        view: [] string;
        view.data  = to_process.data + offset;
        view.count = count;
        process_modules(view);
        offset += count;
    }

    write_harvest();
    // The compiler exits non-zero when any documented workspace fails to
    // typecheck (expected for platform modules), so scripts key on this line.
    print("[generate_module_docs] done\n");
}

#run main();

process_modules :: (arr: [] string) {
    assert(arr.count > 0);

    workspaces: Table(Key_Type=Workspace, Value_Type=*Summary);
    defer deinit(*workspaces);

    for arr {
        workspace := compiler_create_workspace(it);
        assert(workspace != 0);

        options := get_build_options();
        options.output_type = .NO_OUTPUT;
        set_build_options(options, workspace);

        doc := New(Summary);
        doc.module_name = it;
        doc.entry_file  = find_entry_file(it);

        table_add(*workspaces, key=workspace, value=doc);
        compiler_begin_intercept(workspace);
    }

    for doc, workspace: workspaces {
        add_build_string(tprint("#import \"%\";", doc.module_name), workspace);
    }

    completed := 0;
    while completed < arr.count {
        message := compiler_wait_for_message();

        found, doc := table_find(*workspaces, key=message.workspace);
        if found process_message(message, doc);

        if message.kind == .COMPLETE completed += 1;
    }

    // Generate output before ending intercepts: the Code nodes we hold
    // belong to the workspaces.
    for doc, workspace: workspaces {
        finalize_module(doc);
        array_add(*summaries, doc);
        compiler_end_intercept(workspace);
    }
}

process_message :: (message: *Message, using doc: *Summary) {
    if message.kind == {
        case .FILE;
            msg_file := cast(*Message_File) message;

            if !msg_file.from_a_string && is_in_this_module(msg_file.fully_pathed_filename, doc) {
                f: Module_File;
                f.name = copy_string(msg_file.fully_pathed_filename);
                array_add(*files, f);
            }

        case .TYPECHECKED;
            tc_message := cast(*Message_Typechecked) message;

            for tc_message.declarations {
                decl := it.expression;

                if decl.node_flags & .CREATED_BY_DESUGARING  continue;
                if decl.flags & .SCOPE_FILE                  continue; // Skip declarations in file scope.
                if !decl.name                                continue; // Ignore anonymous declarations.

                // Skip declarations tagged with @nodoc.
                nodoc := false;
                for note: decl.notes {
                    if note.text == "nodoc" { nodoc = true; break; }
                }
                if nodoc continue;

                // Skip polymorph instantiations; we only document the source declaration.
                if decl.expression && decl.expression.kind == .PROCEDURE_HEADER {
                    header := cast(*Code_Procedure_Header) decl.expression;
                    if header.polymorph_source_header continue;
                }

                filename := get_filename(decl);
                if !is_in_this_module(filename, doc) continue;

                d: Decl_Info;
                d.name     = decl.name;
                d.filename = copy_string(filename);
                d.line     = decl.l0;
                d.decl     = decl;
                array_add(*decls, d);
            }

        case .ERROR;
            // We may not get useful text; recording the fact is enough.
            status = .FAILED;

        case .COMPLETE;
            mc := cast(*Message_Complete) message;
            if mc.error_code != .NONE  status = .FAILED;
    }
}

// module_info.jai checked contains(filename, "modules/<name>"), which
// false-matches name prefixes (GetRect vs GetRect_LeftHanded). Require the
// character after the prefix to be '/', or the remainder to be exactly ".jai".
is_in_this_module :: (filename: string, doc: *Summary) -> bool {
    prefix := tprint("%/%", MODULES_DIR, doc.module_name);
    if !begins_with(filename, prefix) return false;

    rest := filename;
    advance(*rest, prefix.count);

    if !rest return false;
    if rest[0] == #char "/" return true;
    return rest == ".jai";
}

find_entry_file :: (name: string) -> string {
    dir_entry := tprint("%/%/module.jai", MODULES_DIR, name);
    if file_exists(dir_entry) return copy_string(dir_entry);

    single := tprint("%/%.jai", MODULES_DIR, name);
    if file_exists(single) return copy_string(single);

    return "";
}

//
// Textual pre-parse of a source file: comment lines and non-export scope ranges.
//

preparse_file :: (f: *Module_File) {
    contents, ok := read_entire_file(f.name);
    if !ok return;

    lines := split(contents, "\n");

    comments := NewArray(lines.count, string);

    hidden_start := -1;

    for lines {
        line_number := it_index + 1;
        line := trim(it, " \t\r");

        // Track #scope_module / #scope_file ranges. The compiler only exposes
        // SCOPE_FILE on declarations, not #scope_module, so we drop
        // declarations that fall in these ranges ourselves.
        if begins_with(line, "#scope_module") || begins_with(line, "#scope_file") {
            if hidden_start < 0 hidden_start = line_number;
        } else if begins_with(line, "#scope_export") {
            if hidden_start >= 0 {
                array_add(*f.hidden_ranges, .{xx hidden_start, xx (line_number - 1)});
                hidden_start = -1;
            }
        }

        // Record comment lines verbatim (including the "//"), so that a bare
        // "//" line does not terminate a comment block.
        if begins_with(line, "//") comments[it_index] = line;
    }

    if hidden_start >= 0 {
        array_add(*f.hidden_ranges, .{xx hidden_start, xx lines.count});
    }

    f.lines         = lines;
    f.line_comments = comments;
}

is_hidden :: (doc: *Summary, d: Decl_Info) -> bool {
    for * file: doc.files {
        if file.name != d.filename continue;
        for file.hidden_ranges {
            if d.line >= it.first && d.line <= it.last return true;
        }
        return false;
    }
    return false;
}

//
// Module header comment and #module_parameters, harvested textually from the
// entry file (works even for modules that fail to typecheck).
//

harvest_header :: (doc: *Summary, contents: string) {
    lines := split(contents, "\n");

    i := 0;
    while i < lines.count && trim(lines[i], " \t\r") == ""  i += 1;
    if i >= lines.count return;

    first := trim(lines[i], " \t\r");

    if begins_with(first, "/*") {
        depth := 0;
        done  := false;
        while i < lines.count && !done {
            raw := lines[i];

            j := 0;
            while j < raw.count {
                if raw[j] == #char "/" && j+1 < raw.count && raw[j+1] == #char "*" {
                    depth += 1;
                    j += 2;
                    continue;
                }
                if raw[j] == #char "*" && j+1 < raw.count && raw[j+1] == #char "/" {
                    depth -= 1;
                    j += 2;
                    if depth == 0 { done = true; break; }
                    continue;
                }
                j += 1;
            }

            text := trim(raw, " \t\r");
            if begins_with(text, "/*") text = trim_left(advance(text, 2), " \t");
            if ends_with(text, "*/") {
                text.count -= 2;
                text = trim_right(text, " \t");
            }
            array_add(*doc.header_lines, text);
            i += 1;
        }
    } else if begins_with(first, "//") {
        while i < lines.count {
            line := trim(lines[i], " \t\r");
            if !begins_with(line, "//") break;

            text := advance(line, 2);
            if text && text[0] == #char " " text = advance(text, 1);
            array_add(*doc.header_lines, text);
            i += 1;
        }
    }
}

find_module_parameters :: (doc: *Summary, contents: string) {
    idx := find_index_from_left(contents, "#module_parameters");
    if idx < 0 return;

    // Scan forward, matching parens and braces (some directives have a body,
    // e.g. Basic's), skipping comments and strings, to the ';' at depth 0.
    // Comments are dropped and whitespace collapsed, producing one line.
    builder: String_Builder;

    depth := 0;
    last_was_space := false;
    in_string := false;
    block_comment_depth := 0;

    j := idx;
    found_end := false;
    while j < contents.count {
        c := contents[j];

        if in_string {
            append(*builder, c);
            if c == #char "\\" && j+1 < contents.count {
                append(*builder, contents[j+1]);
                j += 2;
                continue;
            }
            if c == #char "\"" in_string = false;
            j += 1;
            continue;
        }

        if block_comment_depth > 0 {
            if c == #char "/" && j+1 < contents.count && contents[j+1] == #char "*" {
                block_comment_depth += 1;
                j += 2;
                continue;
            }
            if c == #char "*" && j+1 < contents.count && contents[j+1] == #char "/" {
                block_comment_depth -= 1;
                j += 2;
                continue;
            }
            j += 1;
            continue;
        }

        if c == #char "/" && j+1 < contents.count && contents[j+1] == #char "/" {
            // Line comment: skip to end of line.
            while j < contents.count && contents[j] != #char "\n" j += 1;
            continue;
        }
        if c == #char "/" && j+1 < contents.count && contents[j+1] == #char "*" {
            block_comment_depth = 1;
            j += 2;
            continue;
        }

        if c == #char " " || c == #char "\t" || c == #char "\r" || c == #char "\n" {
            if !last_was_space append(*builder, " ");
            last_was_space = true;
            j += 1;
            continue;
        }
        last_was_space = false;

        if c == #char "\"" {
            in_string = true;
        } else if c == #char "(" || c == #char "{" {
            depth += 1;
        } else if c == #char ")" || c == #char "}" {
            depth -= 1;
        } else if c == #char ";" && depth == 0 {
            append(*builder, c);
            found_end = true;
            break;
        }

        append(*builder, c);
        j += 1;
    }

    if !found_end return;
    doc.module_parameters = builder_to_string(*builder);
}

//
// Output.
//

finalize_module :: (doc: *Summary) {
    if doc.entry_file {
        contents, ok := read_entire_file(doc.entry_file);
        if ok {
            harvest_header(doc, contents);
            find_module_parameters(doc, contents);
        }
    }

    if doc.status == .OK {
        for * doc.files preparse_file(it);
        emit_module_doc(doc);
    } else {
        emit_stub(doc);
    }
}

// Trim empty lines at both ends; cap at max_lines.
get_trimmed_header :: (doc: *Summary, max_lines: int) -> [] string {
    lines: [] string = doc.header_lines;

    while lines.count && trim(lines[0], " \t\r") == "" {
        lines.data  += 1;
        lines.count -= 1;
    }
    while lines.count && trim(lines[lines.count-1], " \t\r") == "" {
        lines.count -= 1;
    }
    if lines.count > max_lines lines.count = max_lines;

    // Re-trim trailing empties after the cap.
    while lines.count && trim(lines[lines.count-1], " \t\r") == "" {
        lines.count -= 1;
    }

    return lines;
}

// A comment line that itself begins a Markdown fence would corrupt the .md
// structure; indent it four spaces so it renders as literal text instead.
emit_header_line :: (builder: *String_Builder, line: string) {
    if begins_with(trim(line, " \t"), "```") append(builder, "    ");
    print_to_builder(builder, "%\n", line);
}

Entry :: struct {
    name:     string;
    file:     string;  // Stripped of the modules prefix.
    line:     s32;
    comments: string;  // "//..." lines, newline-terminated, or "".
    text:     string;  // Printed declaration.
}

compare_entries :: (a: Entry, b: Entry) -> int {
    r := compare(a.name, b.name);
    if r return r;
    r = compare(a.file, b.file);
    if r return r;
    if a.line != b.line return a.line - b.line;
    return compare(a.text, b.text);
}

// The contiguous //-comment block immediately above a declaration.
get_doc_comments :: (doc: *Summary, d: Decl_Info) -> string {
    file: *Module_File;
    for * doc.files if it.name == d.filename { file = it; break; }
    if !file || !file.line_comments.count return "";

    idx := d.line - 2;  // Index of the line above the declaration.
    if idx < 0 || idx >= file.line_comments.count return "";
    if !file.line_comments[idx] return "";

    start := idx;
    while start > 0 && file.line_comments[start-1] start -= 1;

    // A comment block starting at line 1 is the file header, not a doc comment.
    if start == 0 return "";

    builder: String_Builder;
    for i: start..idx {
        append(*builder, file.line_comments[i]);
        append(*builder, "\n");
    }
    return builder_to_string(*builder);
}

// Verbatim source text of a declaration, by line range. Used for struct/union
// declarations: Program_Print in this beta drops the first statement of every
// plain struct body (its .STRUCT case passes starting_index=1, "skip the
// union tag", unconditionally), so print_declaration loses members like
// Vector3's "x, y, z: float;". Returns "" if the range is unavailable.
get_source_text :: (doc: *Summary, d: Decl_Info) -> string {
    file: *Module_File;
    for * doc.files if it.name == d.filename { file = it; break; }
    if !file || !file.lines.count return "";

    decl := d.decl;
    l0 := decl.l0;
    l1 := decl.l1;

    expr := decl.expression;
    if expr {
        if expr.l1 > l1 l1 = expr.l1;
        if expr.kind == .STRUCT {
            s := cast(*Code_Struct) expr;
            if s.block && s.block.l1 > l1 l1 = s.block.l1;
        }
    }

    if l0 < 1 || l1 < l0 || l1 > file.lines.count return "";

    builder: String_Builder;
    for i: l0-1..l1-1 {
        append(*builder, trim_right(file.lines[i], " \t\r"));
        if i != l1-1 append(*builder, "\n");
    }
    return builder_to_string(*builder);
}

emit_module_doc :: (using doc: *Summary) {
    types, constants, procedures, variables: [..] Entry;

    for decls {
        if is_hidden(doc, it) continue;

        e: Entry;
        e.name     = it.name;
        e.file     = strip_modules_prefix(it.filename);
        e.line     = it.line;
        e.comments = get_doc_comments(doc, it);

        text: string;
        if it.decl.expression && it.decl.expression.kind == .STRUCT {
            // Work around a Program_Print bug; see get_source_text.
            text = get_source_text(doc, it);
        }
        if !text text = trim(print_declaration(it.decl), " \t\r\n");
        if !text continue;

        // print_declaration omits the ';' on header-only procedures (and some
        // constants); add it back unless the text ends with a body.
        if !ends_with(text, ";") && !ends_with(text, "}") {
            text = tprint("%;", text);
        }
        e.text = text;

        expr := it.decl.expression;
        constant := (it.decl.flags & .IS_CONSTANT) != 0;

        if constant && expr && (expr.kind == .STRUCT || expr.kind == .ENUM) {
            array_add(*types, e);
        } else if constant && expr && expr.kind == .PROCEDURE_HEADER {
            array_add(*procedures, e);
        } else if constant {
            // NOTE: any constant whose expression kind is unhandled (a cast,
            // an ident alias, a literal, ...) still gets emitted here.
            array_add(*constants, e);
        } else {
            array_add(*variables, e);
        }
    }

    quick_sort(types,      compare_entries);
    quick_sort(constants,  compare_entries);
    quick_sort(procedures, compare_entries);
    quick_sort(variables,  compare_entries);

    dedup :: (entries: *[..] Entry) {
        for < i: 1..entries.count-1 {
            a := entries.*[i];
            b := entries.*[i-1];
            if a.name == b.name && a.file == b.file && a.line == b.line && a.text == b.text {
                array_ordered_remove_by_index(entries, i);
            }
        }
    }
    dedup(*types);
    dedup(*constants);
    dedup(*procedures);
    dedup(*variables);

    n_types      = types.count;
    n_constants  = constants.count;
    n_procedures = procedures.count;
    n_variables  = variables.count;

    builder: String_Builder;

    print_to_builder(*builder, "# %\n\n", module_name);

    header := get_trimmed_header(doc, 10);
    if header.count {
        for header emit_header_line(*builder, it);
        append(*builder, "\n");
    }

    if module_parameters {
        print_to_builder(*builder, "Parameters: `%`\n\n", module_parameters);
    }

    emit_section :: (builder: *String_Builder, title: string, entries: [] Entry, blank_between: bool) {
        if !entries.count return;

        print_to_builder(builder, "## %\n```jai\n", title);
        for entries {
            if it_index > 0 && (blank_between || it.comments) append(builder, "\n");
            if it.comments append(builder, it.comments);
            append(builder, it.text);
            append(builder, "\n");
        }
        append(builder, "```\n\n");
    }

    emit_section(*builder, "Types",      types,      blank_between=true);
    emit_section(*builder, "Constants",  constants,  blank_between=false);
    emit_section(*builder, "Procedures", procedures, blank_between=false);
    emit_section(*builder, "Variables",  variables,  blank_between=false);

    write_output_file(doc, *builder);
}

emit_stub :: (using doc: *Summary) {
    builder: String_Builder;

    print_to_builder(*builder, "# %\n\n", module_name);

    reason := ifx status == .SKIPPED
        then "core runtime, not importable"
        else "fails to typecheck on this Linux host";
    print_to_builder(*builder, "Not documented: %.\n", reason);

    header := get_trimmed_header(doc, 10);
    if header.count {
        append(*builder, "\n");
        for header emit_header_line(*builder, it);
    }

    write_output_file(doc, *builder);
}

write_output_file :: (doc: *Summary, builder: *String_Builder) {
    output := builder_to_string(builder);
    output = replace(output, MODULES_PREFIX, "");

    make_directory_if_it_does_not_exist(OUTPUT_DIR, recursive=true);
    filename := tprint("%1%2.md", OUTPUT_DIR, doc.module_name);
    ok := write_entire_file(filename, output);
    if !ok print("[generate_module_docs] ERROR: could not write %\n", filename);
}

write_harvest :: () {
    quick_sort(summaries, (a, b) => compare(a.module_name, b.module_name));

    builder: String_Builder;

    for summaries {
        status_text: string;
        if it.status == {
            case .OK;      status_text = "ok";
            case .FAILED;  status_text = "failed";
            case .SKIPPED; status_text = "skipped";
        }

        print_to_builder(*builder, "== %\n", it.module_name);
        print_to_builder(*builder, "status: %\n", status_text);
        print_to_builder(*builder, "types: %  constants: %  procedures: %  variables: %\n",
                         it.n_types, it.n_constants, it.n_procedures, it.n_variables);
        for line: it.header_lines print_to_builder(*builder, "%\n", line);
        append(*builder, "\n");
    }

    output := builder_to_string(*builder);
    output = replace(output, MODULES_PREFIX, "");

    ok := write_entire_file(HARVEST_PATH, output);
    if !ok print("[generate_module_docs] ERROR: could not write %\n", HARVEST_PATH);
}

//
// Module discovery: single .jai files, plus directories containing module.jai.
//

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
