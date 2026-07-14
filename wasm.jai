// Jai cross-compiled to WebAssembly. Build via build.jai (workspace "Wasm") — a bare
// `jai wasm.jai` on Linux fails at link time: wasm_log_dom below has no native library.
// Jai emits WASM64, so the browser needs its "Memory64" flag enabled; availability per
// browser: https://webassembly.org/roadmap/.
// Run: serve bin/wasm/ with any web server (e.g. python3 -m http.server) and open it;
// file:// will not work, the page must fetch main.wasm.

main :: () {
    // print/log work unchanged: on WASM the runtime routes them through JS-provided
    // imports (wasm_write_string in runtime.js), landing in the browser console.
    print("Hello from OS == .%.\n", OS);    // OS is a compile-time constant: .WASM here.
    log("log() reaches the console too.");

    numbers: [..] int;                      // Heap allocation works: build.jai remaps
    for 1..3 array_add(*numbers, it * 10);  // Default_Allocator to Walloc (no libc malloc).
    print("numbers: %\n", numbers);

    #if OS == .WASM {
        // Target-specific code: this branch exists only in the WASM build.
        context.logger = dom_logger;
        log("This line lands in the page's DOM, not the console.");
        log_error("Errors render red.");
    } else {
        print("Native build: no DOM to log to.\n");
    }
}

// A logger writing into the web page via a JS function.
dom_logger :: (message: string, data: *void, info: Log_Info) {
    wasm_log_dom(message.count, message.data, (info.common_flags & .ERROR) != 0);
}

// Bare #foreign with NO #library: the symbol comes from no linked library — the browser
// supplies it in the "env" import object when instantiating the module. runtime.js
// defines it, alongside wasm_write_string and wasm_debug_break used by the Jai runtime.
wasm_log_dom :: (count: s64, data: *u8, is_error: bool) #foreign;

#import "Basic";
