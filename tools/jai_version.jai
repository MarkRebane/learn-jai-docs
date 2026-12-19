// Keep this probe independent of the examples and module generator.
Jai_Version :: struct {
    installed: Version_Info;
    required:  Version_Info;
    baseline:  string;
}

check_version :: (v: *Jai_Version) -> bool {
    release := compiler_get_version_info(*v.installed);
    print("Compiler: %\nInstallation: %\n", release, compiler_get_base_path());

    readme, ok := read_entire_file(join(#filepath, "../README.md"));
    if !ok return false;
    parts := split(readme, "Use Jai **beta ");
    if parts.count != 2 {
        print("Expected one 'Use Jai **beta X.Y.Z**' requirement in README.md.\n");
        return false;
    }

    closed, baseline := split_from_left(parts[1], "**");
    required, valid := parse_version(baseline);
    if !closed || !valid {
        print("Invalid Jai version in README.md. Expected beta X.Y.Z.\n");
        return false;
    }

    v.baseline = baseline;
    v.required = required;
    print("README: beta %\n", baseline);
    if older(v.installed, required) {
        print("Installed Jai is older than the documented version.\n");
        return false;
    }
    if older(required, v.installed) {
        print("Compiler is newer than the documented version.\n");
    } else {
        print("Compiler matches the documented version. Tag: beta-%\n", baseline);
    }
    return true;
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
