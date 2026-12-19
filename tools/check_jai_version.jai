#import "Basic";
#import "Compiler";
#import "File";
#import "String";

#load "jai_version.jai";

#run {
    set_build_options_dc({do_output=false});
    version: Jai_Version;
    if !check_version(*version) compiler_report("Jai version check failed.");
}
