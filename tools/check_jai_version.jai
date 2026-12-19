// Run before updating the docs: jai tools/check_jai_version.jai
#import "Basic";
#import "Compiler";
#import "File";
#import "String";

#run check_version();

check_version :: () {
    set_build_options_dc({do_output=false});

    installed: Version_Info;
    release := compiler_get_version_info(*installed);
    print("Compiler: %\nInstallation: %\n", release, compiler_get_base_path());

    readme, ok := read_entire_file(join(#filepath, "../README.md"));
    if !ok {
        compiler_report("Cannot read README.md.");
        return;
    }

    parts := split(readme, "Use Jai **beta ");
    if parts.count != 2 {
        compiler_report("Expected one 'Use Jai **beta X.Y.Z**' requirement in README.md.");
        return;
    }

    closed, baseline := split_from_left(parts[1], "**");
    required, valid := parse_version(baseline);
    if !closed || !valid {
        compiler_report("Invalid Jai version in README.md. Expected beta X.Y.Z.");
        return;
    }

    print("README: beta %\n", baseline);
    if older(installed, required) {
        compiler_report(tprint("Installed Jai % is older than the documented beta %.", release, baseline));
        return;
    }
    if older(required, installed) {
        print("Compiler is newer than the documented version.\n");
    } else {
        print("Compiler matches the documented version. Tag: beta-%\n", baseline);
    }
}

parse_version :: (text: string) -> Version_Info, bool {
    fields := split(text, ".");
    if fields.count != 3 return .{}, false;

    numbers: [3] s32;
    for field, i: fields {
        if !field || field.count > 10 return .{}, false;
        for field if !is_digit(it) return .{}, false;
        value, ok, rest := string_to_int(field);
        if !ok || rest || value > 0x7fff_ffff return .{}, false;
        numbers[i] = cast(s32) value;
    }
    return .{numbers[0], numbers[1], numbers[2]}, true;
}

older :: (a: Version_Info, b: Version_Info) -> bool {
    if a.major != b.major return a.major < b.major;
    if a.minor != b.minor return a.minor < b.minor;
    return a.micro < b.micro;
}
