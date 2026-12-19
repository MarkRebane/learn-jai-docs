// Keep this driver independent of the syntax and compiler APIs taught in the examples.
#import "Basic";
#import "Compiler";
#import "File";
#import "File_Utilities";
#import "Process";
#import "Sort";
#import "String";
#import "System";

#load "jai_version.jai";
#load "module_docs_common.jai";

ROOT :: #run join(#filepath, "../");
JAI  :: #run copy_string(get_path_of_running_executable());

#run update();

update :: () {
    set_build_options_dc({do_output=false});
    args := get_build_options().compile_time_command_line;
    if args.count != 1 {
        compiler_report("Usage: jai tools/update_jai.jai - inspect|modules|verify|tag");
        return;
    }

    version: Jai_Version;
    if !check_version(*version) {
        compiler_report("Jai version check failed.");
        return;
    }
    if args[0] == "inspect" {
        if !inspect(version) compiler_report("Could not inspect the compiler release.");
    } else if args[0] == "modules" {
        if !modules(version) compiler_report("Module update failed.");
    } else if args[0] == "verify" {
        if !verify() compiler_report("Verification failed.");
    } else if args[0] == "tag" {
        if !tag_release(version) compiler_report("Release tagging failed.");
    } else {
        compiler_report(tprint("Unknown command '%'.", args[0]));
    }
}

// Compare version numbers, since directory names include zero padding and a host suffix.
previous_reference :: (installed: Version_Info) -> string {
    best: string;
    newest: Version_Info;
    suffix := join("-", os_name());
    names: [..] string;
    collect :: (info: *File_Visit_Info, names: *[..] string) {
        array_add(names, copy_string(info.short_name));
    }
    visit_files(join(ROOT, "modules"), false, *names, collect, visit_files=false, visit_directories=true);
    for name: names {
        if !begins_with(name, "beta-") || !ends_with(name, suffix) continue;
        if name.count <= 5 + suffix.count continue;
        v, ok := parse_version(slice(name, 5, name.count - 5 - suffix.count));
        if !ok || !older(v, installed) continue;
        if !best || older(newest, v) {
            best = name;
            newest = v;
        }
    }
    if !best {
        print("No earlier module reference for %.\n", os_name());
        return "";
    }
    print("Previous reference: modules/%\n", best);
    return join(ROOT, "modules/", best, "/");
}

inspect :: (version: Jai_Version) -> bool {
    previous_reference(version.installed);
    if !older(version.required, version.installed) return true;

    ok, lines := read_lines(join(compiler_get_base_path(), "/CHANGELOG.txt"));
    if !ok return false;
    first := -1;
    for line, i: lines {
        if !begins_with(line, "Version: beta ") continue;
        found, number := split_from_left(advance(line, "Version: beta ".count), ",");
        v, valid := parse_version(trim(number));
        if !valid continue;
        if older(version.installed, v) continue;
        if first < 0 {
            if older(v, version.installed) break;
            first = i;
        }
        if older(v, version.required) break;
        if !older(version.required, v) {
            for j: first..i-1 print("%\n", lines[j]);
            return true;
        }
    }
    print("CHANGELOG.txt does not cover the installed release through beta %.\n", version.baseline);
    return false;
}

// Pass arguments directly. In particular, do not resolve "jai" on PATH in a child process.
command :: (args: .. string) -> bool, string {
    result, output, errors := run_command(..args, working_directory=ROOT, capture_and_return_output=true);
    if result.type != .EXITED || result.exit_code != 0 {
        print("FAIL: % (%)\n%%\n", get_quoted_command_string(args), result, output, errors);
        return false, "";
    }
    return true, output;
}

modules :: (version: Jai_Version) -> bool {
    // Regeneration may succeed while the committed index still needs editing.
    verified, output := command(JAI, join(#filepath, "verify_module_docs.jai"), "-", "regen");
    print("%", output);
    previous := previous_reference(version.installed);
    if !previous || !file_exists(trim_right(DOCS_DIR, "/")) return verified;

    before := documented_modules(previous);
    after := documented_modules(DOCS_DIR);
    for name: before {
        if !array_find(after, name) print("Removed module: %\n", name);
    }
    for name: after {
        if !array_find(before, name) {
            print("Added module: %\n", name);
            continue;
        }
        a := read_api(join(previous, name, ".md"));
        b := read_api(join(DOCS_DIR, name, ".md"));
        if a.stub != b.stub {
            if b.stub print("Now a stub: %\n", name);
            else      print("No longer a stub: %\n", name);
        } else if a.declarations != b.declarations {
            print("Changed API: %\n", name);
            for a.signatures if !array_find(b.signatures, it) print("  - %\n", it);
            for b.signatures if !array_find(a.signatures, it) print("  + %\n", it);
        }
    }
    return verified;
}

Module_API :: struct {
    stub: bool;
    declarations: string;
    signatures: [..] string;
}

// Compare generated declarations, ignoring the module introduction and doc comments.
read_api :: (path: string) -> Module_API {
    api: Module_API;
    ok, lines := read_lines(path);
    if !ok {
        compiler_report(tprint("Cannot compare %", path));
        return api;
    }

    code := false;
    procedures := false;
    builder: String_Builder;
    for line: lines {
        if begins_with(line, "Not documented:") api.stub = true;
        if begins_with(line, "## ") procedures = line == "## Procedures";
        if line == "```jai" { code = true; continue; }
        if line == "```"    { code = false; continue; }
        if !code && !begins_with(line, "Parameters: ") continue;
        if !line || begins_with(trim_left(line), "//") continue;
        print_to_builder(*builder, "%\n", line);
        if procedures array_add(*api.signatures, line);
    }
    api.declarations = builder_to_string(*builder);
    return api;
}

verify :: () -> bool {
    if !build_and_run(false) return false;
    if !build_and_run(true) return false;

    // Keep the standalone compiler's default outputs out of the source tree.
    directory := join(ROOT, ".build/update-jai/");
    if !make_directory_if_it_does_not_exist(directory, recursive=true) return false;
    for name: string.["language", "metaprogramming", "conventions"] {
        source := join(directory, name, ".jai");
        if !copy_file(join(ROOT, name, ".jai"), source) return false;
        if !command(JAI, source) return false;
        if !run_example(directory, name) return false;
    }
    print("Standalone examples: OK\n");

    if !command(JAI, join(#filepath, "verify_module_docs.jai")) return false;
    print("Module docs: OK (%)\n", DOCS_DIR_DISPLAY);
    if !command("git", "diff", "--check", "HEAD", "--", ".") return false;
    print("Git whitespace: OK\n");
    return true;
}

build_and_run :: (release: bool) -> bool {
    build := join(ROOT, "build.jai");
    if release {
        print("Building release...\n");
        if !command(JAI, build, "-", "release") return false;
    } else {
        print("Building debug...\n");
        if !command(JAI, build) return false;
    }
    for name: string.["language", "metaprogramming", "target", "conventions"] {
        if !run_example(join(ROOT, "bin/"), name) return false;
    }

    wasm, ok := read_entire_file(join(ROOT, "bin/wasm/main.wasm"));
    if !ok || wasm.count < 4 || wasm[0] != 0 || wasm[1] != 0x61 || wasm[2] != 0x73 || wasm[3] != 0x6d {
        print("FAIL: expected 00 61 73 6d at the start of bin/wasm/main.wasm\n");
        return false;
    }
    print("Four examples and WASM header: OK\n");
    return true;
}

run_example :: (directory: string, name: string) -> bool {
    exe := join(directory, name);
    if OS == .WINDOWS exe = join(exe, ".exe");
    ok, output := command(exe);
    if !ok return false;
    if !contains(output, join(name, ": OK")) {
        print("FAIL: % did not print '%: OK'.\n%", exe, name, output);
        return false;
    }
    return true;
}

tag_release :: (version: Jai_Version) -> bool {
    if older(version.required, version.installed) {
        print("Update the README to match the compiler before tagging.\n");
        return false;
    }

    // Avoid tagging an enclosing repository when this checkout has no .git of its own.
    ok, prefix := command("git", "rev-parse", "--show-prefix");
    if !ok || trim(prefix) {
        print("Run tag in a Learn Jai Docs checkout at its own Git root.\n");
        return false;
    }
    clean, changes := command("git", "status", "--porcelain", "--untracked-files=normal");
    if !clean || changes {
        print("Commit or set aside outstanding changes before tagging.\n%", changes);
        return false;
    }

    listed, tags := command("git", "tag", "--list", "beta-*");
    if !listed return false;
    for line: split(tags, "\n") {
        tag := trim(line);
        if !begins_with(tag, "beta-") continue;
        other, valid := parse_version(advance(tag, 5));
        if valid && older(version.installed, other) {
            print("Refusing to tag an older release. Found %.\n", tag);
            return false;
        }
    }

    tag := join("beta-", version.baseline);
    resolved, head := command("git", "rev-parse", "--verify", "HEAD");
    if !resolved return false;
    if !command("git", "tag", "-f", tag, trim(head)) return false;
    checked, target := command("git", "rev-parse", "--verify", join("refs/tags/", tag));
    if !checked || trim(target) != trim(head) return false;
    print("Local tag % -> %\n", tag, trim(head));
    return true;
}
