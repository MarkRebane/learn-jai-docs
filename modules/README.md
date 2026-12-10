# Jai Standard Library Modules

Module list for Jai beta 0.3.002. Generate signatures in `modules/<version>-<os>/<Name>.md` with `jai tools/generate_module_docs.jai - modules`.

| Module | What | When |
|---|---|---|
| Adpcm | Encodes and decodes IMA ADPCM audio data. | Use to compress or decompress ADPCM audio samples for playback. |
| Android | Provides bindings and app-lifecycle glue (JNI, camera, media, GLES) for targeting Android. | Android-only; not documented on this Linux host. |
| Atomics | Provides atomic memory operations: load, store, add, swap, and bitwise ops. | Use for lock-free data sharing between threads. |
| Autorun | A metaprogram plugin that runs the compiled program once compilation succeeds. | Use to skip a manual run step after each build. |
| Base64 | Encodes and decodes Base64 and Base64URL strings. | Use to convert binary data to and from a text-safe form. |
| Basic | Supplies core types, formatting, and utility procedures most programs need. | Import in nearly every program for common functionality. |
| Bindings_Generator | Generates Jai wrapper bindings from C/C++ headers. | Use to create Jai bindings for an existing C or C++ library. |
| Bit_Array | Implements a dynamically sized array of bits. | Use to store and query large sets of boolean flags compactly. |
| Bit_Operations | Provides size-generic bit-scan, byte-swap, and popcount procedures. | Use for low-level bit manipulation across integer sizes. |
| Bucket_Array | Stores items in fixed-size buckets so they never move in memory. | Use when you need stable pointers to elements while adding and removing them. |
| BuildCpp | Compiles C/C++ files into a library or executable from a Jai compile-time program. | Use to build a handful of C/C++ files without a separate build system. |
| Check | Implements a metaprogram plugin that checks code for common errors, such as mismatched print() arguments. | Runs by default; call directly for custom or manual error checking. |
| Clipboard | Provides OS clipboard functions for getting and setting text or a bitmap. | Use to read from or write to the system clipboard. |
| Code_Visit | Walks parsed Jai code nodes to collect subexpressions and values. | Use in metaprograms that must traverse or analyze syntax trees. |
| Codex | Exports serialized program metadata (files, procedures, metrics) for external tools. | Use to feed compiled-program information to external analysis or visualization tools. |
| Color_Interpolation | Interpolates colors between keyframes in RGB, HSV, or OKLAB space. | Use to generate smooth color gradients or animations. |
| Command_Line | Parses command-line arguments into a typed struct and tracks which fields the user set. | Use to build a program's command-line interface. |
| Compiler | Exposes the compile-time compiler API, including Build_Options and workspace messages. | Use to write metaprograms that inspect or control compilation. |
| Crc | Computes a 64-bit CRC checksum of a string. | Use to checksum or fingerprint data. |
| Curl | Provides bindings to libcurl for network transfers. | Not documented on this Linux host. |
| Debug | Provides debugging aids: debugger attachment, breakpoints, backtraces, and crash/minidump handling. | Use to add crash handling, asserts, or programmatic breakpoints to a program. |
| Deep_Copy | Recursively copies a value's data, including pointers and strings, into a fresh allocation. | Use to duplicate a data structure without sharing memory with the original. |
| Default_Allocator | Implements Jai's default heap allocator, with optional bounds and argument checks. | Use as the program's standard allocator, or as a base for a custom one. |
| Default_Metaprogram | The metaprogram that runs by default when compiling a Jai program, handling arguments and plugins. | Read to understand the default build process, or copy it to build a custom metaprogram. |
| Example_Plugin | A skeleton plugin showing how to hook the default metaprogram's `-plug` option. | Use as a starting template when writing a custom compile-time metaprogram plugin. |
| File | Wraps the C `FILE` handle for basic file open, read, write, seek, and delete operations. | Use for simple, low-level file I/O and path manipulation. |
| File_Utilities | Utilities for reading, writing, copying, and visiting files and directories. | Use for higher-level file and directory operations beyond basic open/read/write. |
| File_Watcher | Watches directories (recursively) and reports add, modify, and move events. | Use to react to filesystem changes, such as for live-reloading. |
| Flat_Pool | A simpler pool allocator that reserves virtual address space and commits it as it grows. | Use for fast bulk allocation when you want simpler semantics than the original Pool. |
| Float16 | Converts between 16-bit half-floats and regular floats. | Use as a starting point when you need half-float support; it is incomplete. |
| GL | Bindings for the OpenGL API, including procedures, constants, and extension flags. | Use when rendering with OpenGL directly. |
| Gamepad | Controller device support, reading input from gamepads. | Use to detect and read button and axis state from connected gamepads. |
| GetRect | An immediate-mode GUI library for windows, widgets, and layout. | Use to build simple in-program user interfaces, using a right-handed (y-up) coordinate system. |
| GetRect_LeftHanded | A variant of GetRect using a left-handed (y-down) coordinate system. | Use in place of GetRect when rendering is y-down (screen-space). |
| Hash | Hash functions for short strings and small data types, including FNV-1a. | Use for quick hashing of small keys, such as before storing them in a Hash_Table. |
| Hash_Table | A hash table that stores all entries in one contiguous array for good lookup performance. | Use as the general-purpose key/value map for most programs. |
| Ico_File | Creates .ico files from image data. | Windows-only; not documented on this Linux host. |
| Icon | A metaprogram plugin that sets an executable's icon from an .ico file. | Use with `+Icon -icon filename.ico` to embed an icon without writing your own metaprogram. |
| ImGui | Bindings for Dear ImGui. | Use for a full-featured immediate-mode debug or tool UI. |
| Input | Platform-independent input handling for keyboard, mouse, and window events. | Use to read and dispatch user input events. |
| IntroSort | An in-place introsort implementation (quicksort/heapsort/insertion-sort hybrid). | Use to sort arrays with a custom comparison procedure. |
| Iprof | An instrumenting profiler adapted from Sean Barrett's IProf. | Use to measure per-procedure timing by injecting profiling code at compile time. |
| Jai_Lexer | The lexer used to tokenize Jai source code. | Use when writing tools that parse or process Jai source, such as syntax highlighters. |
| Keymap | Maps key presses and modifiers to named commands and procedures. | Use to implement configurable, rebindable keyboard shortcuts. |
| Linux | Raw Linux bindings for epoll, inotify, io_uring, and other syscalls. | Use for low-level, Linux-specific system programming. |
| MacOS_Bundler | Creates a macOS app bundle, including icon conversion and Info.plist generation. | Use when packaging a program as a distributable macOS .app. |
| Machine_X64 | Routines specific to 64-bit x86 (x64) machines, including CPU feature detection. | Use for architecture-specific code that needs x64 instruction capabilities. |
| Mail | Sends plain-text or HTML e-mail, with optional CC, BCC, and attachments. | Not documented on this Linux host. |
| Math | Vector, matrix, and quaternion types and general math procedures. | Use for general-purpose 2D/3D math, such as graphics and geometry code. |
| Memory | Low-level memory copy and allocation-related routines. | Use for manual memory manipulation below the level of an allocator. |
| Metal | Provides Metal API bindings for macOS. | Apple-only; not documented on this Linux host. |
| Metaprogram_Plugins | Generates code to initialize an array of Metaprogram_Plugins from plugin names. | Use when writing a custom metaprogram that loads multiple compiler plugins by name. |
| Minimal_Metaprogram | Provides a minimal metaprogram that skips message interception and most command-line arguments. | Use as a simpler starting point than Default_Metaprogram for writing your own metaprogram. |
| MojoShader | Binds the MojoShader shader-translation library. | Use when parsing or cross-compiling HLSL/Direct3D shaders in a Jai program. |
| Objective_C | Wraps the Objective-C runtime for interacting with macOS APIs like NSEvent and NSTimer. | Apple-only; not documented on this Linux host. |
| Overwriting_Allocator | Wraps an allocator so freed memory is overwritten with a byte pattern. | Use to catch use-after-free bugs cheaply during debugging. |
| PCG | Implements the PCG random number generator. | Use in place of Random when you need PCG's statistical quality or explicit generator state. |
| POSIX | Binds the POSIX API shared by Jai's Unix-based targets. | Use for low-level, cross-Unix system calls not covered by higher-level modules. |
| Performance_Report | Prints the compiler's Polymorph Report as text during compilation. | Use as a metaprogram plugin to inspect polymorphic-procedure instantiation costs. |
| Pool | Allocates memory blocks of varying sizes that share one lifetime, freed all at once. | Use for scratch allocations you'll release together; prefer Flat_Pool for new code. |
| Preload | Supplies the minimal code the compiler needs to compile user source. | Always present implicitly; never import it. |
| Print_Color | Wraps OS console color and style escape codes. | Use to print colored or styled text to the terminal. |
| Print_Vars | Prints expressions alongside their names, types, and values. | Use for quick, labeled debug logging of variables and expressions. |
| Process | Starts and manages other programs in a cross-platform way. | Use to launch subprocesses and read or write their pipes. |
| Program_Print | Prints a compiled program's declarations as source-like text. | Use as a metaprogram plugin (-plug Program_Print) to dump or inspect generated code. |
| Project_Generator | Generates Visual Studio solution files for a Jai program. | Use when you want Visual Studio project files for debugging or building a Jai program. |
| Protocol_For_Memory_Visualization | Defines the wire protocol for streaming allocation data to a memory visualizer. | Use when building or interfacing with a tool that visualizes a program's memory usage. |
| RadixSort | Sorts arrays of u32 or u64 keys by radix sort, returning index order. | Use for fast, stable sorting of large integer or integer-keyed arrays. |
| Random | Implements a simple MCG-type 64-bit random number generator. | Use for fast, seedable pseudo-random number generation. |
| Reflection | Provides runtime introspection of types, enums, and struct fields. | Use to inspect or set values dynamically via Type_Info. |
| Relative_Pointers | Defines relative pointer and relative string types storing offsets instead of addresses. | Use when data must be position-independent, as in relocatable saved structures. |
| Remap_Context | Performs a duck-typed copy between Contexts with matching member names and sizes. | Use in DLLs or static libraries to reconcile their Context with a host program's. |
| Rewrite | A metaprogram plugin that rewrites source files to track API changes. | Use to auto-update code after a language or library change; back up code first. |
| Runtime_Support | Supplies the language runtime: program entry, bounds checks, assertion and crash reporting. | Always present implicitly; never import it. |
| Runtime_Support_Crash_Handler | Installs signal handlers that catch crashes and report them. | Loaded implicitly by the runtime; rarely imported directly. |
| SDL | Provides SDL2 bindings. | Use for cross-platform windowing, input, audio, and graphics via SDL2. |
| SIMD | Prototypes a cross-platform SIMD intrinsics interface. | Experimental; use cautiously when exploring vectorized code. |
| Shared_Memory_Channel | Implements fast inter-process communication via shared memory. | Use to send data between processes on the same machine with low latency. |
| Simp | A simple, easy-to-use framework for drawing graphics. | Use for non-performance-critical rendering, or as a base to customize. |
| Simple_Package | Creates and loads simple archive packages of named data entries. | Use to bundle and read game assets from a single package file. |
| Sloppy_Math | Provides approximate float comparison and type-range helpers. | Use for tolerant floating-point equality checks and querying numeric type limits. |
| Soa | Experimental struct-of-arrays wrapper generated from a given struct type. | Use to prototype SOA data layout; not yet meant for production use. |
| Socket | Helps write cross-platform socket programs. | Use for network programming portable across Windows and Unix. |
| Sort | Provides quicksort for arrays with a comparison or key function. | Use to sort arbitrary arrays, including LINQ-style chained calls. |
| Sound_Player | A revamped system for loading and playing sound effects and music. | Use after calling sound_player_init to play and mix audio in a game. |
| Srgb | Provides sRGB/linear color conversion functions and approximations. | Use to convert colors between sRGB and linear space for rendering. |
| String | Provides string operations beyond the basics found in Basic. | Use for more-involved string manipulation such as searching and comparison. |
| Subtitles | Defines a file format and helpers for game subtitles. | Use to load, format, and export subtitles, including for voice-recording scripts. |
| System | Provides OS-level system queries such as processor count and user info. | Use to query machine name, username, processor count, and system errors. |
| Text_File_Handler | Provides a struct and procedures for parsing custom text file formats. | Use when parsing your own custom file format with comments and version checks. |
| Thread | Provides platform-independent threads, mutexes, and condition variables. | Use when writing multithreaded code portable across platforms. |
| Treemap | Builds squarified treemap layouts for visualizing 2D data, without rendering them. | Use when you need to compute a treemap layout and will render it yourself. |
| Unicode | Provides UTF-8, UTF-16, and UTF-32 conversion routines. | Use when converting text between Unicode encodings. |
| Unmapping_Allocator | Provides an allocator that unmaps freed memory so later references crash immediately. | Use in debug builds to catch use-after-free bugs. |
| Vulkan | Provides Vulkan API bindings. | Use when writing graphics or compute code targeting Vulkan. |
| Wav_File | Parses WAV audio file headers. | Use when reading WAV audio file data. |
| Window_Creation | Provides platform-independent routines for creating and sizing windows. | Use when opening an OS window for rendering or input. |
| Window_Type | Defines the Window_Type alias used by Windows, X11, and similar modules. | Use when you need Window_Type without importing a full platform window module. |
| Windows | Provides Windows API bindings. | Windows-only; not documented on this Linux host. |
| Windows_Registry | Provides a Windows registry API interface. | Windows-only; not documented on this Linux host. |
| Windows_Resources | Manages resource IDs, such as icons and manifests, for Windows executables. | Windows-only; not documented on this Linux host. |
| Windows_Utf8 | Converts strings between wide and UTF-8 encodings for the Windows API. | Windows-only; not documented on this Linux host. |
| X11 | Provides X11 (Xlib) protocol bindings. | Use when writing Linux window and display code directly against Xlib. |
| Xar | Implements the Xar exponential array, giving stable pointers, easy iteration, and constant-time random access. | Use when you need a growable array with stable element pointers and a compile-time capacity limit. |
| Zip_File_Directory | Loads the table of contents (central directory) of a zip file. | Use when you need to read a zip archive's entry list without full zip support. |
| d3d11 | Provides Direct3D 11 API bindings. | Windows-only; not documented on this Linux host. |
| d3d12 | Provides Direct3D 12 API bindings. | Windows-only; not documented on this Linux host. |
| d3d_compiler | Provides bindings for the D3DCompiler shader-compiling API. | Windows-only; not documented on this Linux host. |
| debug_info | Parses debug information in DWARF or CodeView format. | Use when analyzing types and source line information emitted by Jai or other compilers. |
| dxc_compiler | Provides bindings for the DirectXShaderCompiler (DXC). | Windows-only; not documented on this Linux host. |
| dxgi | Bindings for DXGI (DirectX Graphics Infrastructure). | Windows-only; not documented on this Linux host. |
| executable_formats | Parses COFF, ELF, and Mach-O executables and object files, plus AR, Apple Universal Binary, and TBD package formats. | Use to inspect Jai backend output or to build debuggers and other system tools. |
| freetype | Bindings for FreeType 2.12.1, a font rasterization and glyph outline library. | Use to load fonts and rasterize glyphs for text rendering. |
| freetype-2.12.1 | Deprecated alias that re-exports the "freetype" module for old import names. | Use only for backward compatibility; import "freetype" directly instead. |
| generate_c_header | Generates a C header file from a Jai program's exported types and procedures. | Use when building a C-compatible API for a Jai library. |
| linux_build | Build plugin that cross-compiles Jai programs for Linux with a bundled Clang toolchain. | For cross-compiling from Windows; not documented on this Linux host. |
| lz4 | Bindings for LZ4, a fast compression library. | Use to compress or decompress data quickly at low CPU cost. |
| macOS | Bindings for macOS kernel, Mach, CoreFoundation, and kevent APIs, plus CFString helpers. | macOS-only; not documented on this Linux host. |
| md5 | Computes an MD5 hash of a string. | Use for simple checksums, not security-sensitive hashing. |
| meow_hash | Port of Meow Hash, a fast non-cryptographic hash function. | Use to hash large buffers quickly; not for security. |
| meshoptimizer | Bindings for meshoptimizer, a library for optimizing and simplifying 3D meshes. | Use to cut mesh vertex/index counts and improve GPU cache and overdraw performance. |
| nvidia_aftermath | Bindings for NVIDIA Aftermath, a GPU crash-dump diagnostics library. | Windows-only; not documented on this Linux host. |
| nvtt | Bindings for NVIDIA Texture Tools, a texture compression library. | Use to compress textures to GPU formats such as DXT/BC. |
| pl_mpeg | Port of PL_MPEG, a single-file MPEG-1 video and MP2 audio decoder. | Use to decode and play simple video files without external codec libraries. |
| radeon_gpu_analyzer | Binds AMD's Direct3D shader analyzer API. | Use to inspect compiled shader statistics and disassembly on Radeon GPUs. |
| rpmalloc | Bindings for rpmalloc, a fast lock-free general-purpose memory allocator. | Use as a drop-in allocator for multithreaded programs needing low allocation overhead. |
| stb_image | Bindings for stb_image, a library for loading images such as JPEG, PNG, and BMP. | Use to load image files or in-memory buffers into pixel data. |
| stb_image_resize | Bindings for stb_image_resize, a library for resizing images. | Use to scale image pixel data with control over filter and colorspace. |
| stb_image_write | Bindings for stb_image_write, a library for writing images to BMP, PNG, JPG, TGA, and HDR files. | Use to save pixel data to disk or memory in a common image format. |
| stb_vorbis | Bindings for stb_vorbis, an Ogg Vorbis audio decoder. | Use to decode .ogg audio files or streams. |
| telemetry3 | Bindings for the Telemetry profiling library, providing zones, plots, and messages. | Use to instrument code for profiling with the Telemetry visualizer. |
| xxHash | Bindings for xxHash 0.7.0, a fast non-cryptographic hash algorithm. | Use to hash data quickly for checksums or hash tables, not for security. |
