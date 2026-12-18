/*
  verify_module_docs.jai

  Verifies the generated module documentation in modules/<version>-<os>/,
  which is a build artifact, not committed. Runs entirely at compile time;
  produces no executable.

  Usage (from the repo root):

      jai tools/verify_module_docs.jai              # check
      jai tools/verify_module_docs.jai - regen      # regenerate first (slow)

  Exits non-zero if any check fails.
 */

#import "Basic";
#import "Compiler";
#import "File";
#import "File_Utilities";
#import "Process";
#import "Sort";
#import "String";
#import "System";       // get_path_of_running_executable.

#load "module_docs_common.jai";

#run verify();

// Modules the repo's own examples depend on. A stub here means the generator
// could not typecheck the module: a real regression, not a platform quirk.
NEVER_STUB :: string.["Basic", "String", "Math", "Hash_Table", "File", "Sort", "Compiler"];

// Known API surface, spot-checked so that silent emptiness looks like failure.
Spot_Check :: struct {
    module:    string;
    needle:    string;
    anywhere := false;  // By default the needle must start a line.
    note:      string;  // Appended to the failure message.
}

SPOT_CHECKS :: Spot_Check.[
    {module="Basic",      needle="print ::"},
    {module="Basic",      needle="tprint ::"},
    {module="Basic",      needle="array_add ::"},
    {module="String",     needle="split ::"},
    {module="String",     needle="join ::"},
    {module="Hash_Table", needle="Table :: struct"},
    {module="Hash_Table", needle="table_find ::"},
    {module="Hash_Table", needle="#module_parameters", anywhere=true},
    {module="Math",       needle="Vector3 :: struct"},
    {module="Math",       needle="PI ::", note=" (cast-constant regression)"},
];

COMPILER_PATH  :: #run copy_string(get_path_of_running_executable());
GENERATOR_PATH :: #run join(#filepath, "generate_module_docs.jai");

n_failures := 0;

fail :: (message: string) {
    print("FAIL: %\n", message);
    n_failures += 1;
}

verify :: () {
    set_build_options_dc({do_output=false});

    regen := false;
    for get_build_options().compile_time_command_line {
        if it == "regen" regen = true;
        else compiler_report(tprint("Unknown argument '%'. Valid: regen.\n", it));
    }

    if regen regenerate();

    if !file_exists(trim_right(DOCS_DIR, "/")) {
        fail(tprint("% missing; run: jai tools/generate_module_docs.jai - modules", DOCS_DIR_DISPLAY));
        report();
        return;
    }

    documented := documented_modules();

    check_module_list(documented);
    check_readme(documented);
    check_never_stub(documented);
    for documented check_contents(it);
    check_spot_checks();

    report();
}

report :: () {
    if n_failures  compiler_report(tprint("verify_module_docs: % check(s) failed.\n", n_failures));
    else           print("verify_module_docs: OK (%)\n", DOCS_DIR_DISPLAY);
}

// The compiler exits non-zero whenever a documented module fails to typecheck
// (expected for platform modules), so key on the generator's completion line
// rather than its exit code. Running it as a child process also keeps that
// failure out of this program's own exit status.
regenerate :: () {
    print("[verify_module_docs] regenerating %\n", DOCS_DIR_DISPLAY);

    result, output, error_output := run_command(COMPILER_PATH, GENERATOR_PATH, "-", "modules",
                                               capture_and_return_output=true);

    found := contains(output, "[generate_module_docs] done");
    if !found {
        fail("generator did not complete");
        print("%\n%\n", output, error_output);
    }
}

//
// Checks.
//

// One .md per importable module, and nothing else.
check_module_list :: (documented: [] string) {
    expected: [..] string;
    search_and_store_modules(*expected);
    quick_sort(expected, compare_strings);

    compare_name_sets(MODULES_DIR, expected, DOCS_DIR_DISPLAY, documented);
}

// The committed table must list exactly the documented modules.
check_readme :: (documented: [] string) {
    ok, lines := read_lines(README_PATH);
    if !ok {
        fail(tprint("could not read %", README_PATH));
        return;
    }

    listed: [..] string;
    for lines {
        line := trim(it);
        if !begins_with(line, "|") continue;

        fields := split(line, "|");        // fields[0] is empty, before the leading '|'.
        if fields.count < 2 continue;

        name := trim(fields[1]);
        if !name                    continue;
        if name == "Module"         continue;   // Header row.
        if !trim(name, "-: ")       continue;   // Separator row.

        array_add(*listed, name);
    }

    quick_sort(listed, compare_strings);
    compare_name_sets(DOCS_DIR_DISPLAY, documented, "modules/README.md", listed);
}

check_never_stub :: (documented: [] string) {
    for name: NEVER_STUB {
        if !array_find(documented, name) {
            fail(tprint("%.md missing, so it cannot be checked for a stub", name));
            continue;
        }
        ok, lines := read_lines(doc_path(name));
        if !ok {
            fail(tprint("could not read %.md", name));
            continue;
        }
        for lines if begins_with(it, "Not documented:") {
            fail(tprint("%.md is a stub: %", name, it));
            break;
        }
    }
}

// Per-file structure: balanced Markdown fences, and no host path leaked in.
check_contents :: (name: string) {
    path := doc_path(name);

    ok, lines := read_lines(path);
    if !ok {
        fail(tprint("could not read %.md", name));
        return;
    }

    fences := 0;
    leaked := false;
    for lines {
        if begins_with(it, "```") fences += 1;
        if contains(it, "-plug ") fail(tprint("%.md uses the obsolete -plug option", name));
        if !leaked && contains(it, MODULES_DIR) {
            leaked = true;
            fail(tprint("%.md leaks the install path %", name, MODULES_DIR));
        }
    }
    if fences % 2 fail(tprint("unbalanced code fences in %.md", name));
}

check_spot_checks :: () {
    for check: SPOT_CHECKS {
        ok, lines := read_lines(doc_path(check.module));
        if !ok {
            fail(tprint("could not read %.md", check.module));
            continue;
        }

        found := false;
        for lines {
            if check.anywhere  found = contains(it, check.needle);
            else               found = begins_with(it, check.needle);
            if found break;
        }

        if !found fail(tprint("%.md missing '%'%", check.module, check.needle, check.note));
    }
}

//
// Helpers.
//

doc_path :: (module_name: string) -> string {
    return tprint("%1%2.md", DOCS_DIR, module_name);
}

documented_modules :: () -> [] string {
    names: [..] string;

    visitor :: (info: *File_Visit_Info, names: *[..] string) {
        if !ends_with(info.short_name, ".md") return;
        array_add(names, path_strip_extension(copy_string(info.short_name)));
    }

    visit_files(dir_name=DOCS_DIR, recursive=false, user_data=*names, proc=visitor);
    quick_sort(names, compare_strings);
    return names;
}

// Symmetric difference of two sorted name lists. Reporting each difference by
// name says which module drifted, where a count comparison only said that one did.
compare_name_sets :: (a_label: string, a: [] string, b_label: string, b: [] string) {
    i, j := 0, 0;
    while i < a.count || j < b.count {
        order := 0;
        if      i >= a.count  order =  1;
        else if j >= b.count  order = -1;
        else                  order = compare(a[i], b[j]);

        if order < 0 {
            fail(tprint("% has %, missing from %", a_label, a[i], b_label));
            i += 1;
        } else if order > 0 {
            fail(tprint("% has %, missing from %", b_label, b[j], a_label));
            j += 1;
        } else {
            i += 1;
            j += 1;
        }
    }
}
