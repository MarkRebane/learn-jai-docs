// Keep this driver independent of the syntax and compiler APIs taught in the examples.
#import "Basic";
#import "Compiler";
#import "File";
#import "File_Utilities";
#import "String";

#load "jai_version.jai";
#load "module_docs_common.jai";

ROOT :: #run join(#filepath, "../");

#run update();

update :: () {
    set_build_options_dc({do_output=false});
    args := get_build_options().compile_time_command_line;
    if args.count != 1 || args[0] != "inspect" {
        compiler_report("Usage: jai tools/update_jai.jai - inspect");
        return;
    }

    version: Jai_Version;
    if !check_version(*version) {
        compiler_report("Jai version check failed.");
        return;
    }
    if !inspect(version) compiler_report("Could not inspect the compiler release.");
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
