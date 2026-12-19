# Jai standard-library conventions: findings

Deduplicated record of conventions mined from the Jai standard library.
**Unreviewed staging.**
Promote entries to `conventions.jai` after manual review.

The examples target beta 0.3.003.
Prevalence ratings and **[bar]** markers record the original survey.
Corrections below take precedence.

## Provenance

- Mined from beta 0.2.030.
  The references below target beta 0.3.003.
  Corpus:
  `<base>/modules`, `<base>/how_to`, `<base>/examples`, `<base>/CHANGELOG.txt`.
- A 50-agent sweep extracted 761 evidenced records across 8 topics.
  One agent per topic then semantically merged same-meaning records;
  a second agent per topic audited every merge
  claiming two or more corroborating explorers, splitting false merges.
  761 raw records reduced to 237 distinct conventions.
- An earlier adversarial pass verified the strongest claims against the stdlib;
  its verdicts appear under
  [Adversarial verification](#adversarial-verification)
  and are folded into matching entries.

## Reading an entry

Each entry gives the convention, its strongest claimed prevalence,
the count of distinct explorers that corroborated it (of 50),
the raw records merged in, and `file:line` evidence.
**[bar]** marks the 146 entries meeting the `conventions.jai` promotion bar:
prevalence universal or common AND two or more corroborating explorers
(or adversarial confirmation).

## Adversarial verification

An independent pass tested the strongest claims against the stdlib.
Confirmed claims are trustworthy;
refuted or overstated claims are recorded as anti-conventions —
they were expensive to disprove and must not be re-promoted.

### Confirmed

- **Use `tprint` or `print_to_builder` for small formatted strings.**
  737 `tprint` / 336 `print_to_builder` vs 264 raw `append` in modules;
  one `append(builder, tprint(...))` anti-pattern
  (`Program_Print/module.jai:1437`).
  `write_entire_file` has a string overload (`File/module.jai:29`).
- **`String_Builder` self-initializes on first append.**
  Only 13 explicit `init_string_builder` calls in all of modules;
  `write_entire_file(name, *builder)` resets the builder by default
  (`do_reset := true`) on every path, including failure.
- **Error messages name the failing operation and its parameters**
  (command, path, errno).
  Dominant and near-universal in OS-adjacent modules
  (File, Socket, Process, System, File_Utilities);
  rare counterexamples exist (`Process/windows.jai:277`).
- **Scope discipline in `#expand` macros.**
  Bind names exported to the caller with `#scope_bind`
  (`#scope_bind(iterators)(it, it_index);`);
  scratch locals stay unbound
  (`how_to/730_for_expansions.jai:73`, `Hash_Table.jai:272`).
  Four unconverted backtick sites remain and now warn: `Simp/immediate.jai:375`,
  `Iprof/runtime.jai:1098`, `debug_info/dwarf/dwarf.jai:273,343`.
- **`#insert -> string` runs a block at compile time
  and inserts the source text it returns.**
  `Command_Line.jai:63-76` uses `type_info(T)` and a builder.
  `Print_Vars.jai:106-117` builds from arguments.
  `how_to/600_insert.jai:403-405` returns a literal.

### Refuted or overstated (anti-conventions)

- **Struct-member colon alignment is not universal:**
  only ~66% of indent-4 members in modules (16293/24645).
  A frequent idiom, not a rule.
- **Truthiness over `.count` is not universal:**
  123 explicit `.count ==/!=/> 0` and 30 `== ""` comparisons remain in modules.
- **`log(..., flags=.WARNING)` does not displace text prefixes:**
  ~48 flag sites,
  but text prefixes stay common and the flagship example embeds both.
- **"Descriptive names everywhere" overstated:**
  a real tendency (`how_much_of_path_exists_on_the_local_filesystem`),
  but short local names are broadly used;
  not a rule.
- **`result.allocator = temp` on returned `[..]` arrays is a choice,
  not a convention:**
  a genuine idiom
  (72 hits) but a census of functions returning `[..]` found only 4 using temp.
- **`get_quoted_command_string(args,, temp)` for log-only strings:**
  used 6x in Process, contradicted in the same module (`posix.jai:78`).
- **Few macros use `#no_debug`.**
  Only 16 of 256 `#expand` declaration lines use it
  (~6%), 8 of them one copy-pasted macro;
  prominent macros omit it.
  (Side-clause of an otherwise-confirmed scope-discipline claim.)
- **"Validation goes in `#modify`/`#run`,
  never an assert in the generator" does not hold:**
  `#run pre_check(T)` occurs in exactly one file;
  `Objective_C/module.jai:58` asserts inside the `#insert -> string` generator.
  (Side-clause of an otherwise-confirmed codegen claim.)

## Naming

40 distinct conventions; 26 meet the promotion bar.

- **Procedures, variables, and struct fields use lower snake_case.** **[bar]**
  - universal; 50 explorers, 50 raw records.
  - Evidence:
    String_Builder.jai:53 init_string_builder;
    path.jai:140 how_much_of_path_exists_on_the_local_filesystem;
    Basic/module.jai:72 get_command_line_arguments;
    Array.jai:40 array_copy;
    Hash_Table.jai:309 table_add;
    Math/module.jai:257 dot_product;
    Compiler/Compiler.jai:1632 compiler_report;
    how_to/004_arrays.jai:3 arrays_part_1
- **Compile-time constants and enum members use SCREAMING_SNAKE_CASE
  (ALL_CAPS).** **[bar]**
  - universal; 49 explorers, 52 raw records.
  - Evidence:
    String_Builder.jai:20 STRING_BUILDER_BUFFER_SIZE;
    Hash_Table.jai:480 NEVER_OCCUPIED_HASH/REMOVED_HASH/FIRST_VALID_HASH;
    Print.jai:213 MAX_OUTPUT_LENGTH;
    Preload.jai:268 Allocator_Mode { ALLOCATE; RESIZE; FREE; };
    Bit_Operations.jai:9 BITS :: size_of(T)*8;
    CHANGELOG.txt:2976
    module param sdk_level renamed to SDK_LEVEL for consistency;
    how_to/005_strings.jai:363 #string DONE terminator
  - Note: #string here-doc terminator identifiers are also ALL_CAPS
    (DONE, END, HELLO).
    Occasional lowercase deviations exist —
    see the lowercase-constant-exception convention.
- **Struct, enum, and other type names use Ada_Case
  (Capitalized_Snake_Case:
  each word capitalized, underscore-separated).** **[bar]**
  - universal; 47 explorers, 47 raw records.
  - Evidence:
    String_Builder.jai:20 String_Builder :: struct;
    path.jai:22 Path :: struct;
    Hash_Table.jai:103 Table;
    Command_Line.jai:63 Is_Set :: struct;
    File_Watcher/module.jai:15 File_Change_Event;
    Compiler/Compiler.jai:71 Build_Options;
    Preload.jai:71 Type_Info :: struct;
    how_to/006_structs.jai:110
    (author calls capitalizing structs 'my personal style')
  - Note: Two modules deviate
    to CamelCase-without-underscore as their norm (Math, Sort) —
    see the separate CamelCase-struct convention.
- **Module source files that define a major type
  are named in Capitalized_Snake_Case after that type (String_Builder.jai,
  Apollo_Time.jai, Hash_Table.jai, Bucket_Array.jai).** **[bar]**
  - universal; 12 explorers, 12 raw records.
  - Evidence:
    Basic/: Apollo_Time.jai,
    String_Builder.jai, Int128.jai, Memory_Debugger.jai;
    Hash_Table.jai defines Table;
    Bucket_Array.jai defines Bucket_Array;
    Project_Generator.jai, MacOS_Bundler.jai
  - Note: Sort module uses PascalCase-concatenation file names
    (Sort.jai, RadixSort.jai) matching its underscore-free struct style.
    Contrast: some modules use lowercase sub-files
    (see app/subsystem-file convention).
- **Names are long, fully spelled-out descriptive phrases,
  preferred over abbreviations even when very verbose.** **[bar]**
  - universal; 10 explorers, 10 raw records.
  - Evidence:
    String_Builder.jai:102 ensure_contiguous_space_and_return_available_range;
    module.jai:30
    atomic_file_replace_or_just_rename_if_destination_file_does_not_exist;
    Compiler.jai:162
    maximum_array_count_before_compile_time_returns_are_not_reflected_in_ast;
    Print.jai:58 use_long_form_if_more_than_this_many_members;
    Array.jai:158 array_unordered_remove_by_value;
    MacOS_Bundler.jai:54 make_directory_if_it_does_not_exist;
    CHANGELOG.txt:714 find_visual_studio_in_a_ridiculous_garbage_way
  - Note: Sanctioned abbreviations get an explanatory comment
    (Compiler.jai:1743 set_build_options_dc // _dc stands for "during compile").
- **Platform-specific OS files and utility/internal files use lowercase names
  (windows.jai, posix.jai, unix.jai, string_to_float.jai);
  platform files are selected by a `#if OS == { case ...; #load ...; }` switch
  in the module's portable entry file.** **[bar]**
  - universal; 7 explorers, 7 raw records.
  - Evidence:
    File/module.jai:1-8 #if OS #load windows.jai/unix.jai;
    Window_Creation/module.jai:4-12 #if OS switch with #assert(false) default;
    Debug/module.jai:365 #if OS chain of #loads;
    Basic/ dir: string_to_float.jai, float_to_string.jai lowercase utility files
- **Procedure overloading
  (one name, multiple signatures) is preferred over distinct/suffixed names —
  including explicit-state vs context-state convenience pairs (convenience
  marked inline) and in-place-pointer vs value-return pairs.** **[bar]**
  - universal; 5 explorers, 5 raw records.
  - Evidence:
    Basic/module.jai:227/253 max scalar+variadic;
    :188/195 push_allocator;
    Random.jai:9/73 random_get(state) vs inline() using context.random_state;
    Keymap/module.jai:300/306 add_proc overloads
    (Key_Press_Proc vs Key_Hold_Proc);
    Math normalize(*v)/normalize(v), transpose(*m)/transpose(m);
    find_symbol.jai:47/57 do_file overloads
- **Public procedures are grouped by a module/subsystem noun prefix
  (table_, file_, texture_, bitmap_).** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Hash_Table.jai:309 table_add / table_set / table_find_pointer;
    File/unix.jai:7 file_open, :73 file_read, :56 file_close;
    Simp/texture.jai:29 texture_load_from_file;
    CHANGELOG.txt array_add_if_unique / file_get_canonical_path
- **A shadowed/raw parameter is renamed with a leading underscore
  and copied to a clean unprefixed local that holds the normalized value
  (_s->s, _options->options).** **[bar]**
  - common; 4 explorers, 4 raw records.
  - Evidence:
    path.jai:39 parse_path :: (_s: string) { s := _s;;
    bindings module.jai:572 generate_bindings(_options...)
    options := normalize_options(_options);
    Codex/write.jai:224 communication_proc(_p...)
    p := cast(*My_Plugin)_p;
    generate_keys.jai:19 _lines then email := trim(_email, TRIM)
  - Note: One explorer
    (a2907) states the _p shadow idiom as universal within plugin callbacks;
    the dedicated observations rate it occasional-to-common.
- **In application/example code and some modules, source files
  are lowercase snake_case named after their subsystem/domain object,
  aggregated by a same-named loader file via #load;
  the build metaprogram lives in first.jai.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Simp/: bitmap.jai, texture.jai, font.jai;
    module.jai entry;
    backend/ for platform code;
    GUI widgets/: button.jai, checkbox.jai;
    widgets.jai is a 13-line #load loader;
    invaders/source/: entities.jai, pathing.jai;
    invaders/first.jai build metaprogram
  - Note: Directly conflicts with the Cap_Snake type-file convention
    for module sub-files: Basic uses Cap_Snake sub-files, whereas Simp
    (a module) uses lowercase sub-files.
- **Very short single-letter local names
  are idiomatic in tight/algorithmic scopes (a, n, p, i, j, f);
  brevity scales inversely
  with scope while public params get full descriptive words.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Sort.jai:5-24 a, n, p, i, j, t, f;
    IntroSort.jai:84 lo, mid, hi;
    Rewrite.jai:55 source locations l0, c0, l1, c1
  - Note: Source-code locations are conventionally named l0/c0/l1/c1
    (line/column begin/end);
    single capital letters used for compile-time values (P :: size_of(T)).
- **Macro names vary.
  Most start with a lowercase letter, as in `assert` and `push_allocator`.
  Some use `Ada_Case` or `CamelCase`.** **[bar]**
  - The original survey rated capitalized macro names universal
    (3 explorers, 3 raw records).
    The recount refutes that rating.
  - Evidence:
    `Basic/module.jai:97,188`, `Hash_Table.jai:238`, `Apollo_Time.jai:322`.
    Of 256 lines matching `^\s*\w+\s*::.*#expand` in `modules/**/*.jai`,
    184 start the name in lowercase.
    Exclude the commented example at `Bit_Array.jai:106`.
- **A subset of structs use tight CamelCase without underscores
  instead of Ada_Case: math vector/matrix types (Vector3, Matrix4x3, Quaternion,
  Plane3), Basic format-wrapper structs (FormatInt, FormatFloat, FormatArray),
  and Sort types (RadixSort).** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Math/module.jai:215 Vector3, :237 Quaternion;
    Math/matrix.jai:55 Matrix4x3;
    Math/plane.jai:3 Plane3;
    Print.jai:12 FormatInt; also FormatFloat, FormatArray;
    RadixSort.jai:12 RadixSort :: struct
  - Note: For Math and Sort this is the module's norm;
    in Basic it is a deliberate exception limited to format-wrapper structs.
- **Foreign/C bindings keep the upstream library's original identifiers verbatim
  (lowercase-snake C structs like epoll_event;
  SCREAMING C constants like EPOLLIN;
  libevdev_* procs;
  camelCase from ported C reference code)
  rather than restyling to Jai conventions.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Linux/epoll.jai:41 epoll_event, :14 EPOLLIN;
    Gamepad/evdev.jai:15 libevdev_new_from_fd, LIBEVDEV_READ_FLAG_SYNC;
    Unicode.jai:178 trailingBytesForUTF8 (ported from ConvertUTF.h)
  - Note: acaf's camelCase-from-C case
    (Unicode/ConvertUTF.h) is the milder 'tolerated when ported verbatim';
    a506/ac40 concern #foreign bindings and rate it universal.
- **OS-specific procedure variants carry an OS-name suffix
  (_windows/_linux/_macos/_unix)
  and are dispatched from a suffix-free public procedure.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    File_Watcher/module.jai:111
    add_directories -> add_directories_windows/_linux/_macos;
    File/module.jai:205 get_absolute_path_unix / get_absolute_path_windows
- **OS-abstraction procedures carry an os_ prefix
  with identical signatures across every platform branch.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Debug/module.jai os_backtrace / os_abort / os_is_debugger_present;
    Clipboard.jai:7 os_clipboard_get_text / os_clipboard_set_text per OS
- **A procedure acting on its primary struct takes it
  as the first parameter declared `using x: *Type`,
  so struct members are referenced without qualification.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    String_Builder.jai:53 (using builder: *String_Builder);
    Bucket_Array.jai:31 (using array: *T)
- **Module directories use Capitalized_Snake_Case for first-party modules;
  thin foreign-binding/utility modules use lowercase;
  OS-brand modules follow brand casing (macOS).** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    module dirs Basic, Hash_Table, Bindings_Generator, Metaprogram_Plugins;
    CHANGELOG.txt:1369 freetype (lowercase foreign);
    CHANGELOG.txt:1212 modules/macos renamed to modules/macOS
- **A multi-file module's portable entry file is always named module.jai,
  and its filename never repeats the module name.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Code_Visit/module.jai
    and Program_Print/module.jai are the sole files in each module;
    Simp/module.jai as the entry file
- **How-to/tutorial files are named
  with a numeric ordering prefix plus snake_case topic (NNN_topic.jai);
  multi-file examples
  use a same-named directory containing a like-named main file.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    how_to/080_scopes.jai,
    093_operator_overloading.jai, 094_array_operators.jai;
    how_to/151_file_and_global_scopes/151_file_and_global_scopes.jai +
    file_alpha.jai/file_beta.jai
- **Polymorphic type parameters are single capital letters ($T, $S, $N, $R);
  struct compile-time parameters carrying real meaning may
  use full Capitalized words (Payload, Width, Height).** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Array.jai:40 array_copy polymorphic $T;
    how_to/100:150 (array: *[..] $T, item: T);
    how_to/170_modify.jai:154 (a: [] $T) -> $R;
    how_to/160:229 Blentity :: struct (Payload: Type);
    170:403 Bitmap :: struct (Width: s16, Height: s16)
- **A small fixed set of type-level / compile-time procedures use PascalCase,
  breaking the snake_case rule
  (New, NewArray, Initialize, IsScalar, IsAtomicScalar, IsSigned).** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Basic/module.jai:356-378 New/NewArray/Initialize;
    :239 IsScalar;
    Atomics.jai:29 IsAtomicScalar :: (T: Type) -> bool #compile_time;
    :56 IsSigned
  - Note: a96 embeds it in a universal casing record as a recognized set;
    a2032877 rates it occasional.
- **Return values are named in the procedure signature to document meaning,
  especially success flags and dimensions
  (-> success: bool, -> (width, height),
  -> temp_string to document lifetime).** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Simp/module.jai:154 -> chosen_msaa: s32;
    :251 -> width: s64;
    Shared_Memory_Channel/module.jai:103
    -> (success: bool, channel: Read_Channel);
    Gamepad/linux.jai:237 -> temp_string: string
- **Enum values are referenced with leading-dot shorthand
  when the type is inferable (.FREE_ARGUMENTS_ALLOWED, .NONE),
  and `using Enum_Type;` shortens case labels
  in a type-dispatch switch.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Command_Line.jai:139 flags & .FREE_ARGUMENTS_ALLOWED;
    :308 using Type_Info_Tag then case STRING;
    CHANGELOG.txt:551,639 .NONE
- **Namespaced imports are bound
  to a Capitalized identifier matching the module name
  (Math :: #import "Math";) and used via dot access.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    how_to/040_import_and_load/main.jai:43 Math :: #import "Math";;
    dll/main.jai:49 String :: #import "String"; then String.contains(...)
- **Compile-time constant casing occasionally deviates to lowercase snake_case —
  file-scope string/template constants (solution_file_template)
  and boolean config flags (enable_validation_layers).** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Project_Generator.jai:33 solution_file_template :: #string END
    (vs MacOS_Bundler.jai:110 PLIST_HEADER);
    VR/jai_vr.jai:7 enable_validation_layers :: false;
    :10 check_memory_leaks :: !IS_ANDROID
  - Note: A minority/exception convention
    that disagrees with the dominant SCREAMING_SNAKE_CASE rule for constants.
- **File-private/internal helper procedures get a leading-underscore prefix.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: Hash_Table.jai:533 #scope_file _internal_resize_memory
- **OS-specific implementations are prefixed with the platform name
  (posix_) and re-exported
  as unprefixed aliases via constant declarations in a per-OS shim file.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    os/unix.jai:3 visit_files :: posix_visit_files;;
    os/posix.jai:60 posix_visit_files ::
- **A module's namesake or major workhorse procedure is occasionally Capitalized
  like a type (Deep_Copy, Copy_Helper), breaking snake_case.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence:
    Deep_Copy.jai:50 Deep_Copy :: (value: *$T, ...);
    Deep_Copy.jai:119 Copy_Helper :: (data: *void, ...)
- **Baked/format helper procedures keep camelCase names (formatInt,
  formatHex, formatAddress) as a deliberate Basic-module exception.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    find_symbol.jai:230 formatHex :: #bake_arguments formatInt(base = 16);;
    dump_binary_file.jai:1526-1527 formatHex, formatAddress
- **Booleans received from a multiple-return call are named after the value
  with a _success or found_ suffix (frames_success, found_bracket).**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    convert.jai:212 frames, frames_success := read_srt_file(...);
    convert_to_csv.jai:38 found_bracket, left, right := split_from_left(...)
  - Note: Related to signature return-value naming
    but concerns the call-site receiving local.
- **Compiler/runtime plumbing symbols
  (not normal user API) get a double-underscore prefix
  (__jai_runtime_init, __array_bounds_check_fail, __command_line_arguments).**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Runtime_Support.jai:389 __jai_runtime_init;
    :142 __array_bounds_check_fail;
    Preload.jai:344 __command_line_arguments
- **Procedure names carry directional/variant suffixes
  to distinguish related operations
  (_from_left/_from_right, _nocase, _in_place, _copy).**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    String/module.jai:866 find_index_from_left;
    :780 to_lower_in_place;
    :792 to_lower_copy;
    :462 equal_nocase;
    :1262 split_from_right_by_any
- **Constructor procedures use verb-first make_<thing> factory names
  (make_vector3, make_plane, make_translation_matrix4, make_look_at_matrix).**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Math/module.jai:310 make_vector3; make_look_at_matrix;
    plane.jai:12 make_plane
- **Accessor procedures use a get_ prefix
  (get_path_of_running_executable, get_number_of_processors).**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    System.jai:63 get_path_of_running_executable;
    System.jai:90 get_number_of_processors
- **Deprecation follows a gradual protocol:
  mark the old procedure #deprecated, add a temporary _new-suffixed replacement,
  later restore the real name and delete the _new alias
  (table_find_new, string_to_float_new, to_lower_copy_new).**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    CHANGELOG.txt:632,754,1376,1744,2407
    table_find_new / string_to_float_new / to_lower_copy_new
- **A plugin's per-instance state struct is named My_Plugin
  (embedding the base via `#as using base: Metaprogram_Plugin;`),
  and every callback begins by casting the base pointer
  (my := cast(*My_Plugin) p).**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Rewrite.jai:73-74 #as using base: Metaprogram_Plugin;
    :87 my := cast(*My_Plugin) p;
    Codex/write.jai:271-272
- **Each GUI widget pairs a plain-noun entry procedure
  with companion structs suffixed _Theme and _State;
  interaction-state theme fields use suffixes _over/_down/_flash/_pressed
  and _t for 0..1 animation factors.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    button.jai:156 button;
    :459 Button_Theme (surface_color_over/_down/_flash, text_color_pressed);
    :511 Button_State (over_effect_t, down_effect_t);
    checkbox.jai:198 selected_t
- **Public widget procedures take defaulted trailing params in a fixed order
  (theme pointer = null, identifier: s64 = 0,
  loc := #caller_location) so call sites can pass just a Rect and text.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    button.jai:156 (r, text,
    theme: *Button_Theme = null, identifier: s64 = 0, loc := #caller_location);
    body 'if !theme theme = *default_overall_theme.button_theme;';
    checkbox.jai:3,30,52 same shape
  - Note: More a parameter-ordering/API convention than pure naming,
    but mined under the naming topic.
- **Local variables holding math objects
  (matrices/transforms) may be Capitalized (ToRelative,
  Scale, Offset, ToWorld, T), an exception to snake_case for locals.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence:
    treemap/main.jai:182-199
    ToRelative, Scale, Offset, ToWorld, T := ToWorld * Scale * ...;
    codex_view/src/treemap.jai:103-121

## Formatting

19 distinct conventions; 9 meet the promotion bar.

- **Consecutive related declarations, struct fields, enum values, constants,
  and assignments are column-aligned on ':' / '=' / '::' / ':='
  (and on their values) by inserting extra padding spaces
  so like elements line up vertically.** **[bar]**
  - universal; 49 explorers, 51 raw records.
  - Evidence:
    String_Builder.jai:304-306;
    Compiler.jai:30-64;
    Print.jai:365-369;
    Command_Line.jai:80-84;
    Math/module.jai:8-37;
    Linux/module.jai:52-67;
    Bucket_Array.jai:11-12;
    System.jai:12-14
  - Note: Same underlying convention also covers alignment
    of parallel flag-mapping tables, #if-case dispatch tables,
    file-bottom import aliases (occasional), mid-expression parallel arithmetic
    (right/left, bottom/top pairs),
    and inserting spaces before '[' to align subscripts.
    Count corrected: all 49 explorers assert alignment;
    ad8f0aa and a2563105 each contribute two genuine alignment records
    (table+import-alias, decl+mid-expr).
- **Code uses 4-space indentation (spaces, never tabs) with same-line
  (K&R) opening braces on declarations and control statements;
  closing brace sits on its own line.** **[bar]**
  - universal; 48 explorers, 48 raw records.
  - Evidence:
    module.jai:48;
    path.jai:39;
    os/posix.jai:7;
    String_Builder.jai:39-46;
    Memory/x64.jai:12;
    how_to/006_structs.jai:21;
    Compiler.jai:1698;
    POSIX/generate_glibc_bindings.jai:65-90
  - Note: Includes cuddled
    '} else {' and '} else #if OS == .X {' platform chains.
    Rare per-file tab-indented outliers exist (Compiler.jai:1698 one line;
    POSIX/generate_glibc_bindings.jai fully tab-indented),
    showing the spaces rule holds per-file rather than being repo-enforced.
    Count corrected:
    48 of the 49 explorers assert 4-space indentation (only a8c0ac3c,
    whose sole records are braceless-if and alignment, does not).
- **A single-statement if (and if/else,
  for, while) omits braces and puts the statement on the same line,
  typically separated from the condition by two spaces.** **[bar]**
  - universal; 21 explorers, 21 raw records.
  - Evidence:
    path.jai:74-75;
    Array.jai:186;
    String/module.jai:473;
    Math/module.jai:40-41;
    how_to/019_looping.jai:86;
    Jai_Lexer/module.jai:226-227;
    Deep_Copy.jai:51;
    Program_Print/module.jai:398
  - Note: Disagreement on spacing: most sites use two (or more) spaces,
    but several use a single space (e.g. 'if found return file;',
    'if value return value, false;', 'if !node return false;').
- **A backslash inserted inside an identifier (or an escaped space
  '\ ') pads a shorter name so parallel declarations/assignments line up
  in columns without changing the name.** **[bar]**
  - universal; 10 explorers, 10 raw records.
  - Evidence:
    Compiler.jai:451-454;
    Hash_Table.jai:143-144;
    Shared_Memory_Channel/module.jai:125-126;
    Keymap/module.jai:82-83;
    convert.jai:12;
    Remap_Context.jai:114-115;
    Protocol_For_Memory_Visualization.jai:33-34;
    invaders.jai:100
  - Note: A specialized case of column alignment.
    Explorers who isolated this trick as its own convention rated it occasional
    (a3efa7d2, ac40bd4a, a0de1597);
    the universal ratings come
    from members who folded it into the broader alignment convention.
- **Trailing end-of-line comments are separated
  from the code by two or more spaces
  and are column-aligned across adjacent lines.** **[bar]**
  - universal; 6 explorers, 7 raw records.
  - Evidence:
    how_to/002_number_types.jai:12-13;
    how_to/006_structs.jai:111-114;
    Keymap/module.jai:43;
    Command_Line.jai:80-84;
    Linux/module.jai:124-125;
    Compiler.jai:183
- **Code is grouped into small logical stanzas separated by single blank lines
  (including between switch case arms), with multi-line
  '//' explanation paragraphs preceding non-obvious blocks.** **[bar]**
  - common; 3 explorers, 3 raw records.
  - Evidence:
    Command_Line.jai:98-103;
    Command_Line.jai:144-147;
    Program_Print/module.jai:388-440;
    Code_Visit/module.jai:226-249;
    how_to/042_using.jai:13
  - Note: Prevalence set conservatively to match the dedicated observer
    (aff7420b, common);
    two other explorers corroborate blank-line separation
    as a rider within layout rules they marked universal.
- **Long hex/numeric literals use underscore digit grouping in blocks of four
  (e.g. 0x0fc9_4e3b_f4e9_ab32).** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Random.jai:10;
    Crc.jai:2;
    PCG.jai:99;
    Relative_Pointers.jai:84;
    Relative_Pointers.jai:89;
    Reflection.jai:189
  - Note: The Crc table body is an exception.
- **Inside 'if x == {' / 'if mode == {' switch-style blocks,
  case labels are half-indented (2 spaces) with bodies at the next full indent;
  single-line 'case .X; return ...;' arms also appear.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Pool.jai:230-259;
    Flat_Pool.jai:143-144;
    how_to/450_basic_metaprogram/first.jai:84-146;
    how_to/420_command_line.jai:37-44
  - Note: Disagreement: a30c208e rated it common, ab74d446 universal.
- **Trivial one-expression wrapper procedures are written entirely on one line
  with padded braces (e.g. 'saturate :: (f:
  float) -> float {  return Basic.clamp(f, 0, 1);  }').** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Math/module.jai:169-189;
    cephes.jai:108-114;
    POSIX/module.jai:80-86;
    POSIX/module.jai:95-102
  - Note: Not universal:
    cephes.jai:108-114 uses a multi-line body for the same pattern.
- **Constant lookup tables are written as typed array literals
  (u8.[...], u32.[...])
  laid out as space-aligned grids with a fixed number of values per line.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: Unicode.jai:178-187;
    Base64.jai:121-133;
    md5.jai:96-120
- **There is no line-length cap:
  long explanatory trailing comments routinely exceed 150-250 columns
  on a single line rather than wrapping.**
  - common; 1 explorer, 1 raw record.
  - Evidence: Compiler.jai:183;
    Compiler.jai:409;
    Compiler.jai:1711-1712
- **Files are segmented
  with #scope_export / #scope_module / #scope_file directives,
  placing public API first and private globals/helpers
  after the directive rather than relying on naming to hide them.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    module.jai:61;
    module.jai:158;
    module.jai:772;
    active_widgets.jai:31;
    active_widgets.jai:115;
    active_widgets.jai:119
- **Two short, strongly-related full statements may share one line, separated
  by exactly two spaces (e.g. 'd_chunk := *d[it];  s_chunk := *s[it];').**
  - common; 1 explorer, 1 raw record.
  - Evidence: Memory/generic.jai:33;
    Memory/generic.jai:18
  - Note: Distinct from the single-line braceless-if convention:
    this is two independent statements, not a guard body.
- **Higher-precedence multiplication is written
  without surrounding spaces while lower-precedence +/- keeps spaces,
  so spacing visually mirrors operator precedence (e.g. 'x.a*y.a - x.b*y.b').**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    how_to/093_operator_overloading.jai:96-97;
    how_to/010_calling_procedures.jai:446;
    how_to/080_scopes.jai:47
- **Float literals may omit the leading zero,
  as in `.5`, `.15`, or `{.9, .9, .9, 1}`.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    graphs.jai:251;
    graphs.jai:477-480;
    treemap/main.jai:108;
    treemap/main.jai:144-145
  - Note: how_to now teaches the dot-less untyped literal, e.g. {.9, .9, .9, 1}.
- **Compound boolean conditions parenthesize each individual comparison joined
  by && / || (e.g. '(cursor_pos.x >= x0) && (cursor_pos.x <= x1)').**
  - universal; 1 explorer, 1 raw record.
  - Evidence: treemap/main.jai:54;
    graphs.jai:395;
    treemap/main.jai:228
- **Blank-line rhythm: one blank line between procedures within a block,
  two blank lines between major sections;
  long foreign-call argument lists
  are wrapped onto continuation lines indented past the open paren.**
  - common; 1 explorer, 1 raw record.
  - Evidence: System.jai:6-9;
    System.jai:60-63;
    System.jai:153-159
- **Bare braced blocks are used purely to scope/group a logical step,
  opened with a short comment stating what the block does.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    invaders.jai:321-326;
    invaders.jai:345-352;
    invaders.jai:255-269;
    simulate.jai:207-212
- **Conditions of if/for/while are written without surrounding parentheses.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: Bucket_Array.jai:68;
    Bucket_Array.jai:75

## Control flow

24 distinct conventions; 15 meet the promotion bar.

- **Early-out / guard-clause structure dominates:
  check the failure or degenerate case
  and return/continue/break immediately at the top of a procedure or loop body,
  keeping the happy path unindented instead of nesting.** **[bar]**
  - universal; 38 explorers, 38 raw records.
  - Evidence:
    os/posix.jai:61;
    String_Builder.jai:255;
    Array.jai:274;
    Print.jai:758;
    Deep_Copy.jai:168;
    Reflection.jai:73;
    Check/module.jai:34;
    Runtime_Support.jai:132
  - Note: Often paired
    with a short trailing comment explaining why the bail happens
    (e.g. '// Error!', '// Already copied!');
    consecutive guards are often column-aligned.
- **Multi-way dispatch on a value uses the if-case switch form
  'if expr == { case VALUE; ... }' —
  case labels terminated by ';', short bodies on the same line as the case
  (often column-aligned).** **[bar]**
  - universal; 35 explorers, 35 raw records.
  - Evidence:
    Program_Print/module.jai:241-248;
    Print.jai:708;
    Command_Line.jai:311-409;
    Program_Print/module.jai:373-380;
    Jai_Lexer/module.jai:304-311;
    Gamepad/linux.jai:93-170;
    027_if_case.jai:42-56;
    Runtime_Support.jai:509-523
  - Note: Recurring facets described as part of this construct: explicit
    '#through;' for fallthrough, a bare trailing 'case;' as the default arm,
    '#complete' prefixed when exhaustive enum coverage is wanted,
    and case labels commonly half-indented two spaces relative to the 'if'
    (though some files indent a full level).
- **Single-statement if bodies (and often for/while bodies) omit braces
  and sit on the same line as the condition,
  with two (or more) spaces separating condition from statement;
  parallel/stacked guards are frequently column-aligned.** **[bar]**
  - universal; 33 explorers, 33 raw records.
  - Evidence:
    String_Builder.jai:163;
    Basic/module.jai:80;
    Command_Line.jai:405;
    Random.jai:205;
    Pool.jai:145;
    Compiler.jai:1849;
    Sort.jai:6;
    Default_Metaprogram.jai:35
  - Note: Several explorers explicitly extend the no-brace one-line form
    to for and while bodies.
    A few files use a single space (e.g. PCG.jai:65) rather than two.
- **Value-producing conditionals
  use the 'ifx cond then a else b' expression form inline (in initializers,
  arguments, returns, struct literals) instead of an if statement;
  statement-level branching still uses plain if.** **[bar]**
  - universal; 22 explorers, 22 raw records.
  - Evidence:
    String_Builder.jai:58;
    Print.jai:419;
    Atomics.jai:48;
    Apollo_Time.jai:473;
    Runtime_Support.jai:247;
    Thread/thread_group.jai:209;
    Program_Print/module.jai:216;
    025_ifx.jai:55
  - Note: Short/elided-then forms also used:
    'ifx a else b' and 'ifx cond then a'
    (defaulting to zero/null value, e.g. to guard divisors);
    often combined with 'xx' for an implicit cast.
- **for loops rely on the implicit 'it'/'it_index' variables,
  naming an explicit loop variable only when it improves clarity.** **[bar]**
  - universal; 15 explorers, 15 raw records.
  - Evidence:
    path.jai:83;
    module.jai:75;
    Array.jai:213;
    Reflection.jai:211-214;
    Project_Generator.jai:119-121;
    find_symbol.jai:108-114;
    004_arrays.jai:269;
    module_info.jai:369
  - Note: Explicit names appear as 'for path:',
    'for doc, workspace:' etc. when readability warrants.
    Boundary with the counted-range group is fuzzy:
    some members assert implicit-it in range form rather than array form.
- **'for *' iterates by pointer,
  mutating elements in place via 'it.* = ...'.** **[bar]**
  - universal; 10 explorers, 10 raw records.
  - Evidence:
    module.jai:207;
    path.jai:245;
    Reflection.jai:200;
    RadixSort.jai:115-117;
    Default_Metaprogram.jai:338;
    particles.jai:61-66;
    dump_binary_file.jai:192;
    044_using_advanced/main.jai:422;
    Input/module.jai:291;
    module.jai:196
  - Note: Count corrected from 9 to 10: ten distinct explorers (aedb890c,
    a96272a7, a5a41de7, aecf3787, aa226860, a4af66cc, aadea9f9, a974fc08,
    a5b98692, a8bc3b78) each assert an explicit 'for *' pointer-iteration form;
    the original count omitted one.
- **Counted iteration uses inclusive integer ranges
  'for 0..n-1' with the implicit 'it'.** **[bar]**
  - universal; 10 explorers, 10 raw records.
  - Evidence:
    String/module.jai:438;
    Hash.jai:38;
    md5.jai:56-71;
    RadixSort.jai:91;
    Memory/generic.jai:17;
    matrix.jai:376;
    094_array_operators.jai:53;
    040_import_and_load/main.jai:35
  - Note: A named index
    ('for i: 0..n-1') is used when the index is reused or for collapsed 2D loops
    ('for i: 0..3 for j: 0..3').
- **Compile-time branching uses
  '#if' (not runtime 'if') for compile-time-constant conditions,
  including OS/CPU platform dispatch via '#if OS == .X' else-#if chains
  and the '#if OS == { case .WINDOWS; }' switch form.** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    Bucket_Array.jai:127-128;
    Bit_Operations.jai:12;
    System.jai:519-560;
    Thread/primitives.jai:738;
    POSIX/module.jai:27-73;
    CHANGELOG.txt:727;
    module.jai:163-173
  - Note: a5b99cf9 notes first-party code was corrected toward this
    ('Changed if-statements around TEMP_ALLOCATOR_OVERWRITE_MEMORY
    to use #if instead of if');
    aligned #if/else pairs are used to line up statements.
    Membership is fuzzy at the edges (a506de62 supports via evidence, a5d74a96
    via record text) but the count of 6 is defensible under either criterion.
- **Unbounded/retry loops are written
  as an infinite loop with an explicit internal break/return
  rather than encoding the exit condition in the loop header.** **[bar]**
  - universal; 5 explorers, 5 raw records.
  - Evidence:
    Sort.jai:13-25;
    IntroSort.jai:72-79;
    Jai_Lexer/module.jai:430;
    Process/windows.jai:25-39;
    convert.jai:30-33;
    Process/posix.jai:616-629
  - Note: Disagreement on spelling: some explorers use
    'while true' (Sort/IntroSort/windows, plus the EINTR-retry idiom
    'if error_code == EINTR continue;'), while others report
    'while 1' as the norm —
    a9d2ac2b explicitly says 'while 1 (never while true)'.
- **The 'then' keyword in statement-level
  if is optional and used inconsistently,
  coexisting with then-less one-liners in the same files;
  it appears mainly before 'return'.** **[bar]**
  - common; 5 explorers, 5 raw records.
  - Evidence:
    String_Builder.jai:92;
    linux.jai:92;
    Keymap/module.jai:412;
    Gamepad/linux.jai:74;
    Bindings_Generator/module.jai:6272
- **Strings, arrays, pointers, and handles are tested directly for truthiness
  (non-emptiness / non-null) in conditions
  rather than comparing .count or against null explicitly.** **[bar]**
  - universal; 5 explorers, 5 raw records.
  - Evidence:
    Simple_String.jai:2;
    Project_Generator.jai:175;
    MacOS_Bundler.jai:9;
    Rewrite.jai:161;
    convert.jai:118;
    Default_Metaprogram.jai:2
- **Nested-loop control uses labeled
  'continue <name>;' targeting a named outer loop variable.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    path.jai:109-113;
    Deep_Copy.jai:259;
    POSIX/compare_bindings.jai:123-137;
    044_using_advanced/main.jai:220-225
- **Elements are deleted during iteration
  with the 'remove' statement operating on the current element.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    module.jai:234;
    Array.jai:169-172;
    source/simulate.jai:26-32;
    particles.jai:61-66
- **Reverse iteration uses the 'for <' loop form.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    String/module.jai:883;
    String/module.jai:908;
    Memory/generic.jai:29-30
  - Note: Only two explorers reported this facet,
    each within an otherwise-universal for-loop record.
- **Loop-body advancement/cleanup is scheduled with 'defer'
  at the top of the iteration so that 'continue' paths still perform it
  (e.g. 'defer x += 1;').** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence: module.jai:373;
    module.jai:512;
    019_looping.jai:82-89
- **Swaps use multiple-assignment tuple syntax
  ('a, b = b, a;') instead of a temporary or a Swap call.**
  - common; 1 explorer, 1 raw record.
  - Evidence: IntroSort.jai:77;
    RadixSort.jai:313
- **Procedures that build and return a struct follow a 'result' idiom: declare
  'result: T;', fill fields, then 'return result;'.**
  - common; 1 explorer, 1 raw record.
  - Evidence: 044_using_advanced/main.jai:609-618;
    042_using.jai:116-121
  - Note: Off the core control-flow topic;
    concerns return-value construction.
- **`cast,trunc(T)` expresses intentional truncation.
  `cast,no_check(T)` disables range checking.
  `xx` infers the target type.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: `PCG.jai:49`, `Hash.jai:134`, `how_to/002_number_types.jai:61-78`.
  - Note: Off the core control-flow topic;
    concerns cast style.
- **`cast(T) value` remains valid.
  Dereference a pointer with `p.*`.
  The compiler removed `cast.*(T)` and `cast(T).*`.**
  - common; 1 explorer, 1 raw record.
  - Evidence: CHANGELOG.txt:1064;
    CHANGELOG.txt:1100-1101;
    CHANGELOG.txt:2003
  - Note: Off the core control-flow topic;
    sourced from the changelog rather than module code.
    Distinct from the cast-modifier convention
    (syntax/deprecation vs modifier selection).
- **When the enum type is clear, use the leading dot in `.BANANA`
  or `case .APPLE;`.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: `027_if_case.jai:23-32`, `030_any.jai:210`.
  - Note: Widely corroborated indirectly:
    nearly every if-case switch record shows 'case .MEMBER;' literals,
    but only a8c0ac3c asserts it as a standalone convention.
    For untyped struct and array literals, how_to now teaches
    '{' and '[' (e.g. 'return {}');
    modules mostly still write '.{' and '.['.
- **Procedures that mutate a struct take 'using table: *T'
  so the body references fields unqualified (count, slots_filled, entries).**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Hash_Table.jai:173;
    Hash_Table.jai:186;
    Hash_Table.jai:196;
    Hash_Table.jai:212;
    Hash_Table.jai:288;
    Hash_Table.jai:533
  - Note: Off the core control-flow topic.
- **Optional behavior is expressed via boolean default parameters
  (name := false) that callers pass by name
  (for_writing=true, recursive=false), rather than option structs.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: unix.jai:7;
    module.jai:34;
    unix.jai:160;
    unix.jai:171
  - Note: Off the core control-flow topic;
    concerns parameter/API style.
- **Inside if-case switch arms,
  the AST/tagged-union node is downcast into a short one-or-two-letter local,
  often 'using c := cast(*Code_X) node;' so members are referenced bare.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Code_Visit/module.jai:43;
    Code_Visit/module.jai:62;
    Program_Print/module.jai:518;
    Program_Print/module.jai:525
- **API convenience variants are provided by procedure overloading
  (same name, different parameter shapes) rather than option structs.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Simp/module.jai:177;
    Simp/module.jai:203;
    immediate.jai:205-282;
    immediate.jai:110-146
  - Note: Off the core control-flow topic;
    concerns API surface design.

## Error handling & logging

27 distinct conventions; 19 meet the promotion bar.

- **assert() is reserved for programmer-error invariants and preconditions
  (never user-facing/recoverable errors), used liberally,
  and frequently carries an explanatory message —
  often %-formatted showing the offending value —
  and/or a trailing comment stating the assumption.** **[bar]**
  - universal; 39 explorers, 41 raw records.
  - Evidence:
    Array.jai:58 `assert(index >= 0, "index = %", index);`;
    Process/module.jai:174 `assert(exit_timeout_ms >= 0);`;
    Command_Line.jai:357
    `assert(count >= 0); // Because we checked ... when making the members array.`;
    Bucket_Array.jai:83 `assert(unfull_buckets.count > 0);`;
    Thread/thread_group.jai:256
    `assert(initted); // The user should not call shutdown if they did not init.`;
    Keymap/module.jai:139-140
    `assert(keymap || set); assert(!(keymap && set));`;
    010_calling_procedures.jai:34
    `assert(name == "Fred", "Expected % but got %\n", ...)`;
    String/module.jai:808-809
    `assert(index >= 0, "s: % index: % count: %", s, index, count);`
  - Note: The 'assert carries a message' facet
    and the 'assert for invariants' facet were merged as one convention
    (same mechanism);
    assert postconditions are also occasionally checked.
- **Return the status first when a result can be invalid.
  Check it before using the payload,
  as in `success, value := ...; if !success ...`.** **[bar]**
  - The original survey rated the use of status flags universal
    (34 explorers, 35 raw records).
    Their position varies.
  - Evidence:
    os/posix.jai:142 `-> (modtime: Apollo_Time, file_exists: bool)`;
    String/module.jai:470 `-> (found: bool, remainder: string)`;
    Command_Line.jai:415 `get_next_argument -> (success: bool, value: string)`;
    Math/matrix.jai:837
    `inverse -> (success: bool, result: Matrix4)` / :862 `return false, ident;`;
    Shared_Memory_Channel/module.jai:103-105 `return false, .{};`;
    Simple_String.jai:200
    `string_to_int -> result: T, success: bool, remainder: string`;
    POSIX process posix.jai:424
    `read_from_process -> success: bool, output_bytes, error_bytes`;
    CHANGELOG.txt:1744 (Hash_Table success-code-first note)
  - Note: Existing APIs vary.
    `table_find` returns the status first.
    `read_entire_file` returns it last.
    See `CHANGELOG.txt:754,1744-1748`.
- **Library procedures often call `log_error`
  with the operation and its arguments, then return a failure flag.** **[bar]**
  - The original survey rated this universal (24 explorers, 24 raw records).
    The temporary allocators are exceptions.
  - Evidence:
    os/posix.jai:11
    `log_error("Unable to open file '%' for reading.\n", source);`;
    Command_Line.jai:342-343
    `log_error("Value of argument %, '%' was not a float...", ...); success = false;`;
    Pool.jai:108,125 (multi-clause fix-it message);
    cephes.jai:1190-1191
    `Basic.log_error("Argument to %() is too high: %\n", NAME, x); return 0;`;
    System.jai:263-264 (log_error with %, fallback return);
    Simp/bitmap.jai:40,54 (bool return + log_error);
    convert.jai:180 `log_error("Unable to write file '%'!\n", ...)`
  - Exception: The temporary allocators call
    `context.logger` directly on allocation failure
    because formatting a log message needs temporary storage.
    See `Basic/Temporary_Storage_Paged_Alloc.jai:232-234`
    and `Basic/Temporary_Storage_Flat_Pool.jai:227-229`.
- **assert(false) (or #assert(false)) marks unreachable branches
  and unsupported platforms/modes, usually with a comment or message,
  and is often followed by a defensive return.** **[bar]**
  - common; 10 explorers, 10 raw records.
  - Evidence:
    Process/posix.jai:589-590
    `// Without a timeout, waitpid should never return without the child being dead.`
    / `assert(false);`;
    Reflection.jai:245 `case; assert(false); return 0;`;
    Pool.jai:253 `assert(false, "Multithreaded access is not supported...")`;
    Program_Print/module.jai:1290-1291 `assert(false); return false;`;
    immediate.jai:84-88
    `assert(false, "Tried to immediate_flush when no shader was set.\n");`;
    Unmapping_Allocator/module.jai:141
    `assert(false, "Create/Destroy heap are not supported ... (yet?)\n");`;
    019_looping.jai:353-356 `print("THIS NEVER HAPPENS!!!\n"); assert(false);`
- **Top-level programs, CLIs, and examples abort via exit(1)
  (occasionally distinct exit codes per failure) after logging, in contrast
  to library code which returns a failure flag and degrades.** **[bar]**
  - universal; 7 explorers, 7 raw records.
  - Evidence:
    examples/watch.jai:11-12 (log_error then exit(2);
    distinct exit codes 1-4);
    Default_Metaprogram.jai:247-249 `if got_error { exit(1); }`;
    convert.jai:162-163 `log(...); exit(1);`;
    email_keys.jai:37-39
    `log_error("Unable to read the keys file '%'!\n", ...); exit(1);`;
    invaders.jai:260-263 `print(...); exit(1); // Hard-exit for now.`;
    dump_binary_file.jai:28-32 `if !success { log_error(...); exit(1); }`
- **`log_error` messages often suggest a fix or a diagnostic tool.
  Long messages can use `#string`.
  The final newline is optional.** **[bar]**
  - The original survey rated trailing newlines universal
    (6 explorers, 6 raw records).
    The logging tutorial allows either form.
  - Evidence:
    Pool.jai:108,125 (multi-clause fix-it message);
    Flat_Pool.jai:215
    `In Flat_Pool, VirtualAlloc MEM_COMMIT failed with code %: %`;
    Unmapping_Allocator/module.jai:239-241
    `Invalid pointer % ... You could enable MEMORY_DEBUGGER...\n`;
    convert.jai:180 (message ending `!\n`);
    gui active_widgets.jai:130-152 `WIDGET_ERROR_MESSAGE :: #string DONE ...`
  - Evidence:
    `how_to/350_logging.jai:224-232` assigns missing newlines to the logger.
- **Compile-time-known invariants use #assert (optionally with a message);
  misuse detectable at compile time
  uses `#if is_constant(x) #assert false "..."`.** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    Hash_Table.jai:151 `#assert(!(flags & .REVERSE));`,
    :313 `#assert table.LOAD_FACTOR_PERCENT < 100;`;
    String/module.jai:781
    `#if is_constant(s) #assert false "You cannot call to_lower_in_place on constant strings...";`;
    Random.jai:224 `#assert (RANDRANGE & MASK) == 0;`;
    Bit_Array.jai:81 `#assert(flags == 0);`;
    RadixSort.jai:234 `#assert(bucket_count == 1 || ...);`;
    how_to 160:397
    `#assert names_are_consonanty(type_info(T)) "Must pass only...";`
- **Multiple/secondary
  return values are given descriptive names in the signature
  (and sometimes a trailing comment) to document their meaning at call sites,
  even for non-error results.** **[bar]**
  - common; 5 explorers, 5 raw records.
  - Evidence:
    String_Builder.jai:90
    `ensure_contiguous_space -> pointer: *void { // ...or is null if we failed.`;
    Pool.jai:280 `-> inband_size: s64, outband_count: s64`;
    Program_Print/module.jai:443 `-> printed: bool`, :144 `-> new_written: int`;
    Input/windows.jai:559 `-> handled:bool`, :701 `-> was_down:bool`;
    Debug/windows.jai:19 `-> string, should_confirm: bool`
- **On OS-call failure,
  fetch the system error via System.get_error_value_and_string(),
  include both code and string in a log_error message naming the failing call,
  release/clean up handles, then return false.** **[bar]**
  - universal; 5 explorers, 5 raw records.
  - Evidence:
    os/posix.jai:78-79
    `error_value, error_string := get_error_value_and_string(); log_error("Unable to open directory '%': % %", ...)`;
    unix.jai:26-29 / windows.jai:33-36 `System.get_error_value_and_string()`;
    POSIX process posix.jai:77-79
    (get_error_value_and_string then log_error, cleanup, return false);
    Shared_Memory_Channel/posix.jai:132-135
    `In writer_connect(), unable to mmap ... Error code %, %`;
    CHANGELOG.txt:776 (check and log VirtualAlloc failure)
  - Note: Messages are verbose, naming the calling function and its parameters.
- **Log severity is selected via a `flags` argument to log()
  (.WARNING / .ERROR / .VERY_VERBOSE_ONLY);
  log_error is the error-severity shorthand.** **[bar]**
  - common; 4 explorers, 4 raw records.
  - Evidence:
    Default_Metaprogram.jai:79 `log("*** Warning: ...", flags=.WARNING)`;
    Input/android.jai:317 `log("CONFIG_CHANGED: ...", diff, flags = .WARNING)`;
    module.jai:546 `log("...deprecated...", flags=.WARNING)`;
    Simp bitmap (log(..., flags=.ERROR))
- **Known gaps in error handling
  are flagged in @Incomplete/@Robustness comments (or assert messages)
  rather than actually handled.** **[bar]**
  - common; 4 explorers, 4 raw records.
  - Evidence:
    Bucket_Array.jai:83
    `assert(...); // @Incomplete: Some kind of error handling!`;
    Deep_Copy.jai:171
    `assert(element_size != -1); // @Robustness @Incomplete: ...`;
    PCG.jai:68 `return 0; // to silence the warning.`;
    module.jai:171 `assert(false, "@Incomplete: Unsupported OS");`
- **Build/metaprogram code signals failure via compiler_report
  (often compiler_report(tprint(...))), compiler_set_workspace_status(.FAILED),
  or exit on a non-.NONE Message_Complete error code —
  the compiler-driver analogue of returning false.** **[bar]**
  - common; 4 explorers, 4 raw records.
  - Evidence:
    POSIX/generate.jai:10-12,20-22 (compiler_set_workspace_status(.FAILED));
    how_to/450_basic_metaprogram/first.jai:145 (compiler_report(tprint(...)));
    VR/first.jai:33,113
    (compiler_report + compiler_set_workspace_status(.FAILED));
    :84-86 `if mc.error_code != .NONE { exit(1); }`;
    Jai_Lexer/examples/lex_all_files.jai:52-53 (log_error then exit(1))
- **Normal/progress output uses print()/log() with Jai `%` substitution
  (never printf-style format specifiers);
  demo and tutorial code carries no error handling —
  correctness is asserted, output is printed.** **[bar]**
  - common; 4 explorers, 4 raw records.
  - Evidence:
    how_to 094_array_operators.jai:56
    `assert(sum == ...)` with `print("x is %\n", x)` throughout;
    how_to 050_this.jai:127-128 (assert) / 042_using.jai:23-26 (print with %);
    Project_Generator.jai:357
    `print("Generating project '%'\n", project_name);`;
    how_to/420_command_line.jai:52-53 (plain print for status)
- **Rather than aborting at the failure site,
  code sets a sticky boolean or flag bit on the struct/state
  (.FAILED / reported_error / fatal_error / got_error) and keeps going,
  checking or acting on it later.** **[bar]**
  - common; 3 explorers, 3 raw records.
  - Evidence:
    String_Builder.jai:39-41
    `flags: enum_flags { INITIALIZED; FAILED; // If we ever fail to allocate...`,
    :297-300 `if !bytes { flags |= .FAILED; return false; }`;
    Jai_Lexer/module.jai:279-289
    (report_parse_error sets lexer.reported_error = true) AND
    Check/module.jai:79 `fatal_error := false;` (both from explorer a9d2ac);
    Default_Metaprogram.jai:147
    `got_error = true;`, :247-249 `if got_error { exit(1); }`
  - Note: Corrected from explorer_count 4 to 3:
    only 3 distinct explorers assert this —
    String_Builder (a2d3da), Jai_Lexer+Check
    (both a9d2ac2bd9e60a772, one source record), Default_Metaprogram (a4af66).
    The prior count double-counted a9d2ac's two evidence sites
    (Jai_Lexer reported_error and Check fatal_error) as separate members.
- **Failure detail beyond pass/fail is conveyed with enums:
  either a status/result enum returned in place of a bool,
  or a bool plus a separate error-reason enum
  (`return false, .REASON;`).** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Compiler.jai:1667-1675
    `get_root_type -> (status: Get_Root_Type_Status, ...)` enum begins
    `UNINITIALIZED :: 0; // We should never return this.`;
    Keymap/module.jai:319-327
    `-> (success: bool, error_type: Add_Mapping_Error_Type)`
    / `return false, .NONSENSICAL_MODIFIERS;`
  - Note: Status enums put a sentinel first member (UNINITIALIZED/UNSET :: 0).
    A third explorer (acafe5) observed the result-enum form
    (Unicode_Result) but was counted under the success-flag convention.
- **Error logging can be suppressed by callers who expect failure,
  either via a context flag or a per-call parameter.** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Print.jai:177-181
    `if context.print_style.log_runtime_errors { log_error(...) } assert(false);`;
    unix.jai:26 (log_error gated behind a `log_errors := true` parameter)
  - Note: `file_open` now logs by default on all platforms.
    Pass `log_errors=false` to report the failure yourself.
    See `CHANGELOG.txt:20-21`, `File/windows.jai:21,34-37`,
    and `File/unix.jai:7,25-28`.
- **Log/error messages are prefixed with a bracketed module tag
  (e.g. [Iprof], [Autorun], [Codex]).** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Iprof/options.jai:35
    `log_error("[Iprof] Command line: Argument to -min_size...")`;
    Codex/write.jai:203 `log("[Codex] Writing file '%'.\n", filename)`;
    Autorun.jai:39 `log("[Autorun] Running: %\n", ...)`
  - Note: Two distinct explorers: Iprof (adcde8) and Codex+Autorun (both a2907).
- **assert is implemented as an #expand #no_debug macro gated
  by the ENABLE_ASSERT module parameter so it compiles away
  (and stays off the call stack);
  extra/expensive checks are gated behind `#if ENABLE_ASSERT`.** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Basic module.jai:92-103 (assert macro, comment
    'so that it doesn't annoy you by being on the call stack');
    String_Builder.jai:137 `#if ENABLE_ASSERT assert(...)`
- **Detected API misuse
  (especially in debug builds) emits a verbose multi-line explanation
  via log_error (plus extra log calls),
  then assert(false) and returns a failure value.** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Thread/primitives.jai:643-649
    `Basic.log_error("Attempt to lock mutexes out of order.\n"); Basic.log(...x3); assert(false);`;
    Unmapping_Allocator/module.jai:239-241
    `log_error("Invalid pointer % ... enable MEMORY_DEBUGGER...\n"); assert(false); return false;`
- **Internal errors in code-emitting modules are logged with a loud banner
  ('****************************') plus source location `%:%`,
  then the code degrades
  by emitting an @Incomplete marker into its output instead of crashing.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Program_Print/module.jai:1275-1276,339-340
    `log_error("**************************** @Incomplete expression.kind % ... at %:%\n", ...); print_to_builder(builder, "XXX (@Incomplete: %)", ...)`
- **Assertions encode documented preconditions,
  but assertions later found incorrect
  or overly strict are treated as bugs and removed.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    CHANGELOG.txt:813 (added assertion that input length > 0);
    CHANGELOG.txt:711 (removed incorrect assertions from utf8_next_character);
    CHANGELOG.txt:2701 (fixed an incorrect assert)
- **The runtime-support layer (bounds/cast checks,
  assertion failures) writes a full human-readable explanation —
  including expected ranges and 'Site is file:line' —
  to stderr (to_standard_error=true),
  prints a stack trace, then calls my_panic()/debug_break().**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Runtime_Support.jai:144-163
    (__array_bounds_check_fail message + my_panic());
    Runtime_Support.jai:180-217 (__cast_bounds_check_fail prints valid range);
    Runtime_Support.jai:69-110
    (runtime_support_assertion_failed walks context.stack_trace);
    Runtime_Support.jai:365-368 (my_panic writes 'Panic.\n' then debug_break())
- **Some low-level routines treat invalid input (null pointer,
  zero count) as a silent no-op early return, with no error return or logging.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: RadixSort.jai:66 `if input == null || count == 0 return;`
  - Note: Observed in a single performance-sensitive module;
    scope is likely limited to low-level/hot-path code.
- **printf-style procedures take `(format: string, arguments: .. Any)`
  and are annotated with the `@PrintLike` note,
  which the Check module verifies at compile time.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Jai_Lexer/module.jai:279-293 (three procedures ending `} @PrintLike`);
    Check/module.jai:202-219 (is_printlike checks note text "PrintLike")
- **Debug print statements are left commented out in the source
  rather than deleted.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Project_Generator.jai:336,341-342,411 (commented-out `//print(...)` lines)
- **`#modify` blocks reject a polymorph by returning false plus a second string
  return value describing the failure to the user.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence:
    how_to 170:266
    `case; return false, "Unsupported argument type to multiply_add.";`;
    how_to 170:404
    `return Width >= Height, "Width of a Bitmap must be >= Height.";`
- **`log` calls `context.logger`.
  Override `logger` and `logger_data` for one call with `,,`,
  or for a block with `push_context`.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    `how_to/225_comma_comma.jai:92`,
    `how_to/350_logging.jai:56-71,129-147,222-235`.

## Memory & strings

28 distinct conventions; 17 meet the promotion bar.

- **Short-lived / transient data is allocated
  from temporary storage so it never needs an explicit free.
  Mechanisms include tprint,
  the `,, temp` / `,, allocator=temp` call-site override,
  setting `array.allocator = temp` (or temporary_allocator) on a [..] array,
  temp_c_string/talloc/copy_temporary_string, push_allocator(temp),
  and New(...,, temp).** **[bar]**
  - universal; 34 explorers, 34 raw records.
  - Evidence:
    os/posix.jai:88 join(dir_name, "/", name,, temp);
    path.jai:167 push_allocator(temp);
    String/module.jai:635-636 result: [..] Any; result.allocator = temp;;
    Command_Line.jai:226-230 helps.allocator = temp;;
    Command_Line.jai:263 tprint("-%", it.name);
    windows.jai:278 alloc((MAX_PATH + 1) * size_of(u16),, temp);
    Thread/primitives.jai:79 Utf8.utf8_to_wide(name,, Basic.temp);
    checkbox.jai:18 tprint / color_animation_editor.jai:393
    sorted.allocator = temp (a3efa7d2);
    Iprof/runtime.jai:358 New(Report,, temporary_allocator) (adcde8d4);
    how_to/200_memory_management.jai:725,741-742
  - Note: The single most widely-observed convention.
    Corrected 31->34: the merge omitted a3efa7d2
    (mis-slotted under `= ---` because its id resembles a3e02d2b;
    it is actually a distinct temp-storage explorer) among others.
    Verified by complement:
    exactly 15 of 49 distinct explorers assert NO temp-storage rule, so 34 do.
    Members use varied surface syntaxes for the same underlying choice:
    route transient allocations to the temporary allocator.
- **Resource cleanup is paired
  with acquisition using defer placed immediately after the acquiring call
  (defer free/array_free/deinit/close/release/CoTaskMemFree,
  etc.), including heap results freed via defer free;
  the same idiom covers conditional defer, paired state toggles
  (push_scissor/defer pop_scissor),
  and defer for loop-iterator advancement / loop increments.** **[bar]**
  - universal; 25 explorers, 25 raw records.
  - Evidence:
    os/posix.jai:14 defer free(data);
    File/module.jai:37,49 defer file_close;
    File/windows.jai:301 defer CoTaskMemFree;
    posix.jai:260 defer close_and_reset(*status_read_handle);
    Unicode.jai:156
    defer { // So that 'continue' etc will still move the iterator.;
    Project_Generator.jai:359-376 x := print_...();
    defer free(x);
    codex_view/src/treemap.jai:91-92 Simp.set_scissor(p0, p2);
    defer Simp.clear_scissor();
    018_print_functions.jai:31 defer free(sprint_result);
    Default_Metaprogram.jai:65 defer index += 1;
    button.jai:161 defer stop_using_state(state);
    module.jai:956 defer free(...)
    (a3efa7d2)
  - Note: Corrected 24->25: added a3efa7d2,
    which pairs acquire/release via defer
    (defer stop_using_state, defer free) but was mis-slotted under `= ---`.
    Mutex lock/defer-unlock members (add13fad, a2032877) are carved out
    into the dedicated mutex group and not double-counted here.
- **Strings and text output are assembled with a stack-declared
  `builder: String_Builder;` mutated by pointer via append/print_to_builder,
  then finalized with builder_to_string(*builder) (or flushed directly
  with write_entire_file).** **[bar]**
  - universal; 19 explorers, 19 raw records.
  - Evidence:
    Command_Line.jai:67-75 builder: String_Builder; print_to_builder(...);
    return builder_to_string(*builder);
    Print.jai:326-341 print/sprint bodies;
    module.jai:102-123 ensure_contiguous_space zero-copy read;
    Base64.jai:70-102;
    Project_Generator.jai:114-126;
    save.jai:15-17 print_to_builder(*builder, set);
    write_entire_file(filename, *builder);
    convert.jai:137-143,175 write_entire_file;
    Metaprogram_Plugins.jai:151-171;
    Iprof/instrument.jai:206,222 builder_to_string (adcde8d4)
  - Note: Verified 19 distinct.
    Distinct string-composition mechanism from tprint/sprint.
    One member (a3455006) uses the zero-copy
    ensure_contiguous_space_and_return_available_range/advance pair
    to read OS data straight into builder buffers.
- **Growable data uses `[..] T` dynamic arrays filled
  via array_add passing the array by pointer (array_add(*arr, x));
  array_add with no value returns a pointer
  to the new element for in-place init;
  managed/cleared with array_free/array_reset/array_reserve/array_resize,
  with variadic and `..` spread multi-add.** **[bar]**
  - universal; 15 explorers, 15 raw records.
  - Evidence:
    Default_Metaprogram.jai:252 p := array_add(*plugins_to_create);
    ... p.name = "Check";;
    Default_Metaprogram.jai:277 array_reserve(*absolute_files, files.count);
    019_looping.jai:583-584 result: [..] string;
    array_add(*result, .. THE_TEAS);
    Keymap/module.jai:479 array_add(*dest.procs, ..source.procs);
    100:158-161 numbers: [..] int; array_add(*numbers, 22);
    POSIX/generate.jai:91-110 variadic array_add;
    codex_view/src/main.jai:178-179 array_add/reset/resize, for *;
    module.jai:52 changes: [..] File_Change;
  - Note: Verified 15 distinct.
    One member (ab024457) adds that fixed-size arrays use typed literals,
    e.g. string.["a","b"] / int.[1,2].
- **Locals that will be fully overwritten
  before use are declared explicitly uninitialized
  with `= ---` instead of being default-initialized.** **[bar]**
  - universal; 13 explorers, 13 raw records.
  - Evidence:
    String_Builder.jai:207 result: string = ---;;
    module.jai:403 result: [] T = ---;;
    Pool.jai:319 new_block: *Memblock = ---;;
    RadixSort.jai:276 link: [256]*u32 = ---;;
    Math/module.jai:450;
    matrix.jai:116;
    093_operator_overloading.jai:87 r: Complex = ---;;
    Runtime_Support.jai:54-56 s: string = ---; (a3e02d2b);
    Reflection.jai:187 high: u64 = ---; (aecf3787)
  - Note: Verified 13 (a2d3da8d,
    a96272a7, a633310d, af4063e8, aecf3787, a30c208e,
    aa226860, ac0511d8, a9d2ac2b, a2032877, a3e02d2b, ab024457, a337d464).
    Note: a3efa7d2 is NOT a member (its rule is temp-storage, not `= ---`);
    the Runtime_Support member is a3e02d2b.
- **Data that must outlive temporary storage is explicitly allocated to persist
  (copy_string, copy_to_permanent, sprint, New) and explicitly freed;
  string ownership is manual and frequently documented in comments
  (who owns / who frees).** **[bar]**
  - universal; 9 explorers, 9 raw records.
  - Evidence:
    path.jai:236-250 copy_to_permanent/free_permanent;
    module.jai:206,303 copy_string persisted;
    Program_Print/module.jai:1422-1423 file = New(Output_File);
    file.name = copy_string(name);
    Default_Metaprogram.jai:284 sprint("%/%", old_wd, it);
    Keymap/module.jai:302 // We don't copy this string...;
    Keymap/module.jai:110 for keymap.mappings free(it.command_string);
    Clipboard.jai:30 // Allocated via alloc; should be manually freed.;
    codex_view/src/main.jai:204-207 free then copy_string;
    POSIX/generate.jai:1059-1062 push_allocator + copy_string (a506de62)
  - Note: Verified 9 (aedb890c, a5a41de7,
    ac32dd36, a4af66cc, adcde8d4, a506de62, acbd4eb5, ab147e81, a44bf8a3).
    The tprint-vs-sprint choice (transient in temp / persistent
    via sprint) is captured jointly by this rule and the temporary-storage rule;
    mechanisms for persisting vary
    (copy_string, sprint, copy_to_permanent, New).
- **Allocators are selected explicitly at the call site
  with the `,,` override syntax (e.g. free(buf,, allocator),
  New(T,, allocator)) rather than by swapping context.allocator.** **[bar]**
  - universal; 7 explorers, 7 raw records.
  - Evidence:
    String_Builder.jai:74 free(buffer,, allocator=allocator);
    String_Builder.jai:296 alloc(size_of(Buffer)+subsequent,, allocator);
    Array.jai:248 free(array.data,, array.allocator);
    Hash_Table:179,200 Basic.free(table.entries.data,, table.allocator);
    Bucket_Array.jai:172 New(My_Bucket,, allocator);
    Pool.jai:144,311;
    Flat_Pool.jai:54 New(Thing,, a);
    Input/windows.jai:303 wide_to_utf8(file_name_wide,, allocator);
    RadixSort.jai:39-40,51-52 realloc/free(...,, allocator) (aa226860)
  - Note: Corrected 6->7: added aa226860 (RadixSort),
    which states "all alloc/free calls pass it via the ',, allocator' syntax" —
    identical in kind to the two container-field explorers
    (a22fe048, a97362573) the merge already included here.
    Distinct from the temp-storage convention:
    this is the general syntax/idiom for naming ANY allocator,
    several members explicitly contrasting it with swapping context.
- **Functions that return temp-allocated (or otherwise caller-owned) data
  document the lifetime contract in a comment, typically on the return type:
  `-> string /* Temporary Storage */`, `// Returns a temporary string.`,
  `// Array in temporary storage.`, or `// Returns a slice of the input.`
  vs `// replace() allocates its output.`** **[bar]**
  - universal; 5 explorers, 5 raw records.
  - Evidence:
    Hash_Table:407 -> [] table.Value_Type /* Allocated
    with the temporary allocator! */;
    String/module.jai:1091 // Returns the same string or a temporary string.;
    module.jai:53 -> [..] string { // Array in temporary storage.;
    windows.jai:13 get_working_directory :: () -> result:
    string /* Temporary Storage */;
    macos.jai:24 // Returns a temporary string.;
    System.jai:18,27,48
  - Note: Verified 5 (a22fe048, a633310d, a345500f, af4063e8, a82121e9).
- **Pointer dereference uses postfix `.*`;
  write-through-pointer
  uses the `(.*) cast(*T) ptr = value` dereference-cast idiom.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Array.jai:96 (array.data + array.count).* = item;;
    Command_Line.jai:316 (.*) cast(*string) slot = copy_string(value);;
    md5.jai:30-31 dst.* = cast(u64)...;
    Reflection.jai:148 (.*)cast(*s8) pointer = xx,no_check value;;
    Relative_Pointers.jai:157 (.*) cast(*type) pointer_address = 0;
  - Note: Verified 4 (a61b3372, aff7420b, acafe5d5, aecf3787).
    Combines postfix `.*` deref with the write-through cast specialization;
    all four members reference `.*` dereference
    so the union is one pointer-idiom convention.
- **reset_temporary_storage() is called once per main-loop iteration
  to reclaim per-frame scratch temp allocations.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    012_temporary_storage.jai:135 reset_temporary_storage() at end of loop;
    treemap/main.jai:103;
    codex_view/src/main.jai:186;
    invaders.jai:290 reset_temporary_storage();
    VR/jai_vr.jai:151 reset_temporary_storage() each frame
  - Note: Verified 4 (a13a3e4d, ab147e81, a5b986928, a44bf8a3).
- **Long-lived container structs store their own `allocator: Allocator` field
  (captured on first use via remember_allocators,
  or defaulted lazily to context.allocator)
  and pass it explicitly to every alloc/free/New/NewArray.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Hash_Table.jai:559 Basic.NewArray(n, Entry, true,, table.allocator);
    Bucket_Array.jai:7,32,172 for all_buckets free(it,, allocator);
    Bit_Array.jai:13-15 Basic.NewArray((count+63)>>6, s64,, array.allocator);
    RadixSort.jai:28 allocator : Allocator;;
    RadixSort.jai:39-40 realloc(...,, allocator);
    RadixSort.jai:145 defer free_resources(*radix)
  - Note: Verified 3 (a22fe048, a97362573, aa226860).
    Capture mechanism varies among members
    (remember_allocators vs lazy context.allocator default vs plain
    stored field).
- **Heap-allocated objects/entities are created with New/NewArray/alloc, tracked
  (often in [..] arrays),
  and freed with explicit paired frees at teardown, commonly via an overloaded
  per-type release/deinit proc calling free/array_free.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Simp/texture.jai:35,51;
    Autorun.jai:59,98-99 array_free(p.args); free(p);
    source/simulate.jai:30-31 remove it; free(it);
    release overloads: entities.jai:59, pathing.jai:18, levels.jai:118
  - Note: Verified 3 (a5d74a96, a2907ae8, a5b986928).
- **Long-lived / bulk-lifetime allocations use a Pool allocator:
  New(Pool) or a local Pool + set_allocators,
  pushed via push_allocator(pool_allocator_proc, *pool),
  and released with defer release/deinit.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    module.jai:84-89,:192,:460 (Pool, set_allocators, push_allocator);
    module.jai:591-601 pool: Pool; defer { ... release(*pool);
    } set_allocators(*pool);
    push_allocator(pool_allocator_proc, *pool);
  - Note: Verified 2 (a5a41de7, a87f85b2).
    ab74d446 mentions pool/push_context only
    in passing inside a temp-storage rule
    and does not detail the Pool+set_allocators+release idiom,
    so it is not counted here.
- **Strings are constructed manually by declaring the string uninitialized
  (`s: string = ---;`)
  and assigning its `.data` and `.count` fields directly.** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Jai_Lexer/module.jai:469-471;
    Check/module.jai:360-363 manual c.data/c.count (a9d2ac2b);
    Runtime_Support.jai:54-56 s: string = ---;
    s.data = ...; s.count = ...; and :134-136 in to_string (a3e02d2b)
  - Note: Verified 2 (a9d2ac2b, a3e02d2b).
    Note a3efa7d2 (near-identical id) is NOT a member here —
    it is a temp-storage explorer, not a manual-string-construction one.
    Paired with the `= ---` uninitialization convention.
- **Deliberately leaking short-lived allocations is treated
  as acceptable in throwaway tools / metaprograms,
  and the choice is stated in a comment.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Rewrite.jai:309-311
    We don't heap-allocate because we just leak everything anyway;
    convert.jai:224 // We just leak the frames, why not?
  - Note: Verified 2 (a2907ae8, a0de1597).
    Prevalence inherited from a bundled 'universal'-tagged record (a2907ae8);
    in practice limited to throwaway tools/metaprograms —
    the other member (a0de1597) tagged it common.
- **Large / multi-line literal string constants
  use `#string ... END` heredocs, appended verbatim to builders.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Project_Generator.jai:114-126 append(*builder, project_file_tail);
    MacOS_Bundler.jai:70,110;
    module.jai:10069-10081 GENERATED_FILE_HEADER :: #string END ... END;
    module.jai:394-456 append(*builder, #string DONE ... DONE)
  - Note: Verified 2 (afacd147, a87f85b2).
- **Mutex critical sections lock immediately followed by `defer unlock(*m)`;
  the lock/defer-unlock pair is wrapped in an explicit bare block `{ ... }`
  when the lock must release before the function ends,
  and an explicit unlock is used instead when minimizing hold time.** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    Thread/thread_group.jai:444-445 lock(*mutex);
    defer unlock(*mutex);
    vs :349-361 explicit unlock;
    Overwriting_Allocator/module.jai:149-162 bare-block lock/defer-unlock;
    Unmapping_Allocator/module.jai:233-246
  - Note: Verified 2 (a2032877, add13fad).
    A specialized instance of defer-pairing,
    distinguished by the bare-block / early-release nuance;
    carved out of the general defer group to avoid double-counting.
- **String routines return zero-allocation views (slices)
  into their input wherever possible, allocating output only when unavoidable.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    String/module.jai:892,904,916,1014,1054
    // Returns a slice of the input string.;
    String/module.jai:774 // replace() allocates its output.
  - Note: Singleton (a633310d), paired
    by that explorer with the return-lifetime documentation convention.
- **Casts that may truncate are made explicit
  with `xx,no_check` or `cast,no_check(T)`.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Reflection.jai:148 xx,no_check value;;
    Reflection.jai:213 cast,no_check(T) info.values[it_index]
  - Note: Singleton (aecf3787).
- **Procedures operating on a struct take the receiver
  as `using x: *T` so its fields are referenced unqualified in the body.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: Pool.jai:139,182,192,307,316;
    Flat_Pool.jai:101,118,126,196,224
  - Note: Singleton (a30c208e).
- **Structs expose alternate views of the same memory
  via `#overlay` members instead of unions (component arrays, sub-vectors);
  anonymous in-proc unions are used for float/bit-pattern punning.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Math/module.jai:209-243 #overlay xy/yz/component;
    Math/module.jai:118-138,197 union { u: u32; f: float; };
    matrix.jai:6-8;
    plane.jai:6-8
  - Note: Singleton (ac0511d8).
- **`#import` is placed inside a procedure body with a named binding
  (`Basic :: #import "Basic";`) to keep utility deps out of module scope
  and minimize metaprogram startup cost.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence: Compiler.jai:1853,1866,1940 with rationale comment 1928-1933
  - Note: Singleton (a2dadb5a).
- **Allocated strings get an explicit trailing zero byte that is excluded
  from `.count`, cross-referenced with a `:ZeroTermination` comment label.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Jai_Lexer/module.jai:697-699 result_string[len] = 0;
    // :ZeroTermination ... result_string.count = len;;
    Jai_Lexer/module.jai:751-753 alloc_string(len+1)
  - Note: Singleton (a9d2ac2b).
- **Reset a struct through a pointer with `x.* = {};`.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Simp/texture.jai:105 texture.* = {};
    Basic/Memory_Debugger.jai:637 packed.* = .{};
  - Note: Singleton (a5d74a96).
    `how_to` now teaches the dot-less `{}`;
    Simp/texture.jai:105 uses it.
- **Fixed-size stack buffers
  (e.g. `buf: [4096] u8;`) are preferred over heap allocation for OS calls.**
  - common; 1 explorer, 1 raw record.
  - Evidence: System.jai:23,52,64,199,302,309
  - Note: Singleton (a82121e9).
- **A temporary-storage mark is saved and restored around a scope
  (get_temporary_storage_mark / defer set_temporary_storage_mark)
  to reclaim temp allocations made inside it.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Project_Generator.jai:292-293 mark := get_temporary_storage_mark();
    defer set_temporary_storage_mark(mark)
  - Note: Singleton (afacd147).
- **Resource handles carry sentinel default values
  (`s32 = -1`, `HANDLE = INVALID_HANDLE_VALUE`)
  and are released through close_and_reset-style helpers
  that close the handle and reset it back to that sentinel.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    module.jai:214 handle: s32 = -1;;
    windows.jai:366,371 HANDLE = INVALID_HANDLE_VALUE;
    posix.jai:634-643 close_and_reset;
    posix.jai:260 defer close_and_reset(*status_read_handle)
  - Note: Singleton (a3455006).
- **The temporary allocator is referred to as `temp` / `temporary_allocator`
  (the double-underscore `__temporary_allocator` form was removed),
  and the ecosystem is deliberately moving AWAY
  from procedures that implicitly allocate their result
  in Temporary_Storage toward explicit allocator selection
  via the `,,` operator.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    CHANGELOG.txt:693,1820
    scan() no longer allocates its result in Temporary_Storage by default;
    CHANGELOG.txt:2604 ,, allocator-replacement;
    CHANGELOG.txt:4149
  - Note: Singleton (a5b99cf9), sourced from the compiler CHANGELOG;
    a directional/meta observation rather than an in-code pattern.

## CLI & program structure

17 distinct conventions; 10 meet the promotion bar.

- **In library/module source files,
  #import statements are grouped at the BOTTOM of the file (after the code,
  under a #scope_module/#scope_file directive), not at the top.** **[bar]**
  - universal; 32 explorers, 32 raw records.
  - Evidence:
    String/module.jai:1568-1580;
    Command_Line.jai:289;
    Bucket_Array.jai:154-156;
    Reflection.jai:279-281;
    Math/module.jai:1040-1046;
    how_to/100:891-895;
    Code_Visit/module.jai:360-362;
    POSIX/generate.jai:1148-1155
  - Note: Placement varies by file KIND and explorers DISAGREE:
    several found examples/apps put imports at TOP
    while library files use bottom (a9d2ac2, ab024457);
    a8bc3b785 found runtime CLI at bottom but metaprograms at top,
    whereas a5b986928 found the OPPOSITE
    (game app imports at top, build metaprogram at bottom).
    Cited exceptions: POSIX/generate_glibc_bindings.jai:43-47,
    020_type_info.jai:12, convert_to_csv.jai:14-17.
    Many members also note the imports
    carry named bindings and/or per-import justifying comments
    (see separate conventions).
    Audit: explorer_count 32 verified conservative
    (37+ distinct explorers actually assert import-placement-at-bottom);
    not inflated;
    single coherent placement convention
    with honestly-noted file-kind variation.
- **In how_to/example files, main :: () is a thin driver
  placed at the bottom of the file that calls the topic/demo procedures
  (defined above it) in sequence, printing a blank line
  ('\n') or a '--- Section ---' banner before each call.** **[bar]**
  - universal; 7 explorers, 7 raw records.
  - Evidence:
    010_calling_procedures.jai:495-504;
    011_context.jai:331-349;
    019_looping.jai:685-707;
    042_using.jai:321-357;
    080_scopes.jai:350-377;
    how_to/100:857-888;
    730_for_expansions.jai:463-488
  - Note: ab74d44675 adds that for build metaprograms user CLI args come
    from get_build_options().compile_time_command_line
    after the lone '-' separator.
    Audit: 7 distinct explorers
    (a13a3e4d, a8c0ac3c, a974fc08, a337d464, ab024457, ab74d446, a829edf6a);
    count correct.
- **Imports are written as Capitalized named-constant bindings
  and used qualified at call sites (Basic :: #import "Basic";
  -> Basic.foo), often with selective symbol aliasing (assert :: Basic.assert)
  or using,only(...), rather than open/bare imports.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    System.jai:536-540;
    Pool.jai:120-121;
    Flat_Pool.jai:183-186;
    Thread/module.jai:66-76;
    Shared_Memory_Channel/module.jai:335-364;
    Gamepad/example.jai:1-3
  - Note: ac40bd4a contrasts the two audiences: library/module code
    uses named+qualified imports (short local aliases P::Posix,
    W::Windows inside procs), while example/application code uses bare
    '#import "Basic";' and calls unqualified.
    Widely observed as a secondary facet by many imports-at-bottom members too,
    so real corroboration is broader than 4.
    Audit: 4 distinct explorers (a82121e9,
    a30c208e, a2032877, ac40bd4a) all genuinely assert named-binding form;
    count correct.
- **Files are laid out public-API-first, with private helpers, constants,
  and globals fenced behind #scope_module / #scope_file / #scope_export
  directives (visibility partitioned inline within one file,
  not via separate headers).** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Random.jai:220;
    PCG.jai:113;
    Hash.jai:141;
    IntroSort.jai:23;
    Compiler.jai:2034
  - Note: Near-universal;
    also asserted as a secondary clause by most imports-at-bottom members.
    a2dadb5ad rated it only occasional but others universal.
    Audit: cited members a7bc814838, aa226860, a2dadb5ad;
    convention asserted by 10+ explorers
    so count of 4 is conservative and not inflated.
- **A module/program is a single compilation unit assembled via #load:
  module.jai (or an app's build.jai/main.jai) primarily #loads
  sibling implementation files, with #module_parameters at the top.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Compiler/module.jai:1-3;
    Simp/module.jai:38;
    Simp/module.jai:331-340;
    treemap/build.jai:1-23;
    codex_view/src/main.jai:20-28
  - Note: Disagreement on how thin module.jai is: a2dadb5ad found it a bare stub
    (only header comment + #load),
    while a5d74a967 found it holding #module_parameters + the module's own API
    and #loading its files near the bottom.
    Audit: 3 distinct explorers (a2dadb5ad, a5d74a967, ab147e813);
    count correct.
- **A helper procedure used by only one procedure is nested INSIDE
  that procedure's body rather than declared at file scope.** **[bar]**
  - common; 3 explorers, 3 raw records.
  - Evidence:
    Reflection.jai:25-68;
    Reflection.jai:145-158;
    019_looping.jai:299;
    025_ifx.jai:247-253;
    invaders.jai:215-222;
    particles.jai:53
  - Note: Also observed by aa226860 (IntroSort/RadixSort nested helpers).
    Audit: 3 distinct members (aecf3787, a8c0ac3c, a5b986928);
    aa226860 correctly kept as corroboration only;
    count correct.
- **Single-use or narrowly-used imports
  are scoped LOCALLY inside the procedure body (or #if branch) that needs them,
  rather than declared at file scope.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Runtime_Support.jai:305;
    Runtime_Support.jai:438;
    Runtime_Support.jai:453;
    Random.jai:153;
    Random.jai:62
  - Note: Corroborated as a secondary pattern
    by numerous imports-at-bottom members (e.g. local
    'System :: #import "System";',
    'Compiler :: #import', 'String :: #import' inside proc bodies).
    Audit: 2 distinct explorers
    (a3e02d2b, a7bc814838) both assert local scoping;
    count correct.
- **Platform-specific code is split into per-OS files
  (windows.jai/posix.jai/linux.jai/macos.jai) selected
  by '#if OS == .X { #load "x.jai";
  }' in module.jai;
  each per-OS file defines identically-signed procedures
  and parallel platform structs (Process_Platform / *_Os_Specific)
  that the shared struct embeds via 'using'.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    module.jai:18-28;
    module.jai:195-216;
    windows.jai:365-373;
    Gamepad/module.jai:28-36;
    Shared_Memory_Channel/module.jai:25-29;
    posix.jai:1-11
  - Note: Smaller divergences handled by inline '#if OS == .MACOS {' blocks;
    platform-specific imports guarded inside #if OS blocks are also observed
    as a secondary pattern by a5a41de77, a633310d1, a2032877.
    Audit: 2 distinct explorers (a345500f, ac40bd4a);
    count correct.
- **Command-line arguments are declared as a plain options struct (fields
  with defaults) and parsed via parse_arguments(T) from the Command_Line module,
  returning (success, result, is_set, free_arguments);
  help text is attached via @"?..."
  notes on members and defaults
  via an Argument_Flags enum parameter.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Command_Line.jai:89;
    Command_Line.jai:49-53;
    find_symbol.jai:1-13;
    dump_binary_file.jai:10-24
  - Note: Audit: 2 distinct explorers (aff7420b for the module API definition,
    a8bc3b785 for runtime CLI usage of parse_arguments(Args));
    both assert the parse_arguments(T) convention;
    count correct.
- **Metaprograms/plugins parse arguments manually with an index/cursor-walking
  while loop over args (if/switch on the option string,
  log_error + 'return false' on unknown/missing args,
  cursor += N per consumed arg);
  multi-line help text
  is a HELP_STRING :: #string ... here-doc constant.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Default_Metaprogram.jai:63-65;
    Default_Metaprogram.jai:426-430;
    Minimal_Metaprogram.jai:120-123;
    Rewrite.jai:89-102;
    Codex/write.jai:238-257;
    Codex/write.jai:264-266
  - Note: a4af66cc also documents the broader metaprogram file layout:
    entry procedure first, then '#run,stallable build();',
    imports near the bottom, then file-scope globals + the HELP_STRING heredoc.
    Scope of this convention is metaprograms/plugins, not runtime CLI tools
    (which use parse_arguments).
    Audit: 2 distinct explorers (a4af66cc, a2907ae8);
    both assert the manual cursor-loop + HELP_STRING heredoc convention;
    count correct.
- **Modules self-consciously comment each #import
  to justify why the (often minimal) dependency is pulled in.**
  - universal; 1 explorer, 1 raw record.
  - Evidence: Base64.jai:150-153;
    IntroSort.jai:97
  - Note: The per-import justifying-comment habit is also cited
    by several imports-at-bottom members (af4063e81527:
    '// For contains(), join.';
    acbd4eb5: '// For utf8_next_character, sigh!';
    ab147e;
    a2907ae: '// So we can get at ENABLE_ASSERT.'),
    so it is more widely observed than the single primary member.
- **Build metaprograms use `#run` to create workspaces,
  copy options, and add source.
  Use `set_build_options_dc({do_output=false})`
  to suppress the build executable.
  Intercept messages only when the build needs them.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    dll/build.jai:20-77;
    wasm/first.jai:11-70;
    VR/first.jai:3-125;
    output_types/build.jai:48-101
  - Note: The '#run build();' + set_build_options_dc(.{do_output=false}) tail
    is separately corroborated by ab74d44675
    (rule binned under imports-at-bottom) and a4af66cc.
    how_to now teaches `{` and `[`: set_build_options_dc({do_output=false})
    (420_command_line.jai:59).
- **Foreign-function bindings declare foreign procs
  as 'name :: (args) -> ret #foreign libc;'
  (optionally with a C-name rename string, e.g. #foreign libc "inotify_init1"),
  and hide the library handle at the file bottom
  via '#scope_file' + 'lib :: #library,system "...";';
  module.jai selects the platform's bindings
  via #if OS/#if CPU dispatching to #load.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Linux/epoll.jai:46-56;
    Linux/module.jai:43-45;
    Linux/module.jai:119-132;
    POSIX/module.jai:27-73;
    POSIX/module.jai:119-122
- **Dual-mode generator metaprograms use 'AT_COMPILE_TIME :: true'
  to gate a #if between a #run block (set_build_options_dc({do_output=false});
  read options.compile_time_command_line) and a conventional main(),
  both calling the same generate_bindings(args) procedure.**
  - common; 1 explorer, 1 raw record.
  - Evidence: POSIX/generate.jai:1-24;
    POSIX/compare_bindings.jai:6-12
  - Note: The AT_COMPILE_TIME toggle between a '#run,stallable' branch
    and a runtime main() is also observed by a87f85b23
    (generate_common.jai:5,26-40), binned under imports-at-bottom.
    how_to now teaches `{` and `[`: set_build_options_dc({do_output=false})
    (420_command_line.jai:59).
- **Boolean and configuration arguments are passed
  with explicit named arguments at call sites
  (take_ownership = true, separator = " ", recursive = true) for readability.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Project_Generator.jai:285;
    Project_Generator.jai:301;
    Project_Generator.jai:363;
    MacOS_Bundler.jai:124
- **Small accessor/forwarding procedures are marked 'inline',
  and a single name is overloaded for different argument shapes
  (e.g. append for pointer+length, string, and single byte).**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    String_Builder.jai:143;
    String_Builder.jai:174;
    String_Builder.jai:178;
    String_Builder.jai:183;
    String_Builder.jai:267-278
- **An interactive application's main() follows a canonical shape:
  '#if OS == .WINDOWS' platform setup
  (with a locally-scoped 'Windows :: #import "Windows";'),
  create_window, init calls, then a 'quit := false; while !quit' frame loop
  over Input.events_this_frame ending
  with sleep_milliseconds + reset_temporary_storage;
  mutable program state is held in file-scope globals.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    treemap/main.jai:24-105;
    codex_view/src/main.jai:81-190;
    treemap/main.jai:1-22;
    treemap/main.jai:286-288
  - Note: The file-scope-global program-state habit is also observed
    by a5b986928 (invaders.jai globals).

## Metaprogramming

58 distinct conventions; 32 meet the promotion bar.

- **#expand macros reach into the caller's scope through explicit scope handles:
  a `caller := #scope_caller` default argument read as `caller.x`,
  `defer,scope(caller)` to defer into the caller,
  `return,invoker` to return from the invoking procedure,
  `push_context,defer_pop(caller)`, and a `-> Scope` macro that binds names
  with `#scope_make`/`#scope_bind` and ends with `return,macro_constant s;`
  so the caller writes `using Macro();`.** **[bar]**
  - universal; 10 explorers, 10 raw records.
  - Evidence:
    module.jai:188-202 (push_allocator with defer,scope(caller));
    Hash_Table.jai:150-166 for_expansion / Walk_Table:238-273 (#scope_make;
    #scope_bind(iterators)(hash, index, ...));
    Temporary_Storage_Paged_Alloc.jai:105-108 (defer,scope(caller));
    Memory_Debugger.jai:56-88
    (Preamble return,invoker / defer,scope(caller) / caller.allocator);
    md5.jai:41-50 (commit_pass caller.F);
    Simp/immediate.jai:349-362 (CheckInit -> Scope,
    #scope_bind(scope)(state), return,macro_constant; using CheckInit() at :47);
    Iprof/runtime.jai:1088 (defer,scope(caller) zone_end);
    080_scopes.jai:129-134 (changer caller.x *= times);
    Remap_Context.jai:20-22 (push_context,defer_pop(caller))
  - Note: af4063e8 adds that macro-internal locals
    are double-underscore-prefixed (__mark) to avoid capturing caller names.
- **#run evaluates expressions at compile time and bakes the result
  into constants (also used inside #if conditions, to embed binary assets,
  to build whole array literals, and for entry-point validation).** **[bar]**
  - universal; 10 explorers, 10 raw records.
  - Evidence:
    Command_Line.jai:96 (#run pre_check_members(T));
    module.jai:820 ('memory_... :: #run get_global_data()');
    Project_Generator.jai:251,385 (#run get_path...;
    #if #run get_current_workspace()!=1);
    how_to/044_using_advanced/main.jai:159 (#run -> [] string {...});
    how_to/042_using.jai:258 (#run Crc.crc64);
    080_scopes.jai:97 (#run factorial(9));
    first.jai:6 (#run -> bool {...});
    170:225-228 (#run { counter += 1; } side effect)
- **Modules expose compile-time configuration
  through #module_parameters declared at the top with defaulted named parameters
  (which may include typed procedure defaults
  and inline enum type declarations);
  '#if PARAM' then gates #loads and struct fields.** **[bar]**
  - universal; 8 explorers, 8 raw records.
  - Evidence:
    Iprof/module.jai:9-29 (adcde8d4,
    #module_parameters(IMPORT_MODE:=...){ Import_Mode :: enum u8 {...} });
    Check/module.jai:8 (a9d2ac2b, #module_parameters (CHECK_BINDINGS := true));
    Codex/module.jai:17-31 (a2907ae8, USAGE_MODE enum_flags;
    #if USAGE_MODE & .WRITE #load);
    Memory/module.jai:4-10 (add13fad, defaults with explanatory comments);
    Simp/module.jai (a5d74a96, render_api := Render_API.OPENGL);
    Pool.jai/Default_Allocator/module.jai (a30c208e);
    Input/module.jai:3-10 (aadea9f9, #module_parameters for options);
    GetRect/module.jai:20,90
    (a3efa7d2, #module_parameters + #if selects backends)
  - Note: Count 8 verified via eight distinct explorers;
    original evidence double-cited adcde8d4 (Iprof+Debug) and a2907ae8
    (Codex+Autorun) and omitted a30c208e/aadea9f9/a3efa7d2.
- **Platform/architecture variation selects whole files or procedure definitions
  via top-level '#if OS ==' / '#if CPU ==' chains guarding #load/#import,
  typically ending in '#assert false "Unsupported..."'
  or an empty else.** **[bar]**
  - universal; 7 explorers, 7 raw records.
  - Evidence:
    Memory/module.jai:47-51 (#if CPU==.X64 #load "x64.jai";);
    Pool.jai / Default_Allocator/module.jai:263-264,324 (#assert false);
    Simp/module.jai:56-87 (#assert false "Unimplemented Render Api");
    Runtime_Support.jai:326 (// Let the user fill this in, if desired.);
    system_info.jai:10-14 (#if OS==.WINDOWS);
    invaders.jai:19-31 (#if OS==.NN_SWITCH2);
    VR/first.jai:97-107 (#if OS==.WINDOWS else #if .MACOS)
- **Polymorphic procedures constrain their type parameter
  with a '#modify { ... }' block that inspects Type_Info and returns bool
  (optionally with an error message), and is also used
  to canonicalize a value and deduplicate instantiations.** **[bar]**
  - universal; 7 explorers, 7 raw records.
  - Evidence:
    Command_Line.jai:467-471
    (#modify { return info.type==.STRUCT, "...not a struct!"; });
    Int128.jai:36-48 (#modify return ...INTEGER);
    Hash.jai:104-119 (#modify inspect ti.type, per-branch comments);
    Atomics.jai:97-98 (#modify return IsAtomicScalar(T));
    System.jai:325-331 (#modify rewrites type then return true);
    Codex/serialize.jai:5-14;
    Math/module.jai:142-146 (ac0511d8, #modify returning bool)
  - Note: Count 7 verified via distinct explorers
    (aff7420b, af4063e8, a7bc8148, a2032877, a82121e9, a2907ae8, ac0511d8);
    a82121e9 highlights #modify's use to canonicalize the parameter value
    and deduplicate polymorph instantiations.
- **Compile-time invariants and validation are enforced with #assert
  (struct layout vs offset constants, polymorphic-type constraints in structs
  and bodies, parallel-array/enum consistency,
  and post-procedure unit-test assertions).** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    posix.jai:90 (a345500f, #assert size_of == CMSG_SIZE);
    Relative_Pointers.jai:8 (aecf3787, #assert inside struct);
    Reflection.jai:141 (aecf3787, same explorer, #assert (T==u64)||(T==s64));
    Shared_Memory_Channel/module.jai:100-101 (ac40bd4a);
    recording.jai:232,245,264 (ab147e81, count == enum_highest_value+1);
    dump_binary_file.jai:1482-1487
    (a8bc3b78, six #assert tests after names_are_equal);
    Default_Allocator/module.jai:263-264
    (a30c208e, #assert invariants/#assert false)
  - Note: Count 6 verified via distinct explorers
    (a345500f, aecf3787, ac40bd4a, ab147e81, a8bc3b78, a30c208e);
    original evidence double-cited aecf3787's Relative_Pointers+Reflection
    and omitted a30c208e.
- **#if branches on compile-time constants inside procedure bodies
  for feature/debug gating,
  preferring compile-time selection over runtime branching.** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    Deep_Copy.jai:36-41,56 (#if DC_DEBUG);
    RadixSort.jai:252-259 (#if bucket_count>1);
    100:598 (#if T==string);
    treemap/file.jai (#if VERBOSE log(...));
    module.jai:97-116,153-160 (mid-function #if);
    hash_table_test.jai:225-226 (#if USE_BAD_HASH_FUNCTION)
- **Multi-line/embedded source text uses
  '#string' here-strings with an uppercase terminator
  (conventionally DONE or END), declared as file-scope constants.** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    Default_Metaprogram.jai:430-520 (a4af66cc, HELP_STRING);
    Metaprogram_Plugins.jai:145-149 (a4af66cc, same explorer, CODE template);
    Iprof/instrument.jai:316-319 (adcde8d4, TO_INSERT :: #string DONE);
    Project_Generator.jai:33 (afacd147, #string END);
    email_keys.jai:15-31 (a0de1597, #string DONE);
    output_types/build.jai:7-15 (a44bf8a3, PROGRAM_TEXT :: #string DONE);
    how_to/600_insert.jai (ab74d446, #string DONE for multi-line code)
  - Note: Count 6 verified via distinct explorers
    (a4af66cc, adcde8d4, afacd147, a0de1597, a44bf8a3, ab74d446);
    original evidence double-cited a4af66cc and omitted ab74d446.
- **Compile-time constant parameters are marked with '$' (e.g. $signed:
  bool, $stop_after_first := false, $type := .PERFORMANCE_LOGICAL) and drive
  '#if' branches in the body to specialize the code.** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    Array.jai:158,173,212 (a61b3372, $stop_after_first, $compare;
    #if stop_after_first);
    Command_Line.jai:431-436 (aff7420b, $signed with #if signed);
    Unicode.jai:16,27 (acafe5d5, $strict := false with #if strict);
    Math/cephes.jai:1172,1189,1922-1924
    (ac0511d8, $is_cotangent, $coef with #assert);
    System.jai:90-94 (a82121e9, $type default with #if);
    100:598 (ab024457, #if T==string, two-space one-line form)
  - Note: explorer_count corrected 7->6: only six distinct explorers
    (a61b3372, aff7420b, acafe5d5, ac0511d8,
    a82121e9, ab024457) assert $-constant-parameter-driven #if specialization;
    no seventh member exists in source
    (a97362573's #if is on CPU not on a $ param;
    aecf3787's #if is on a module constant not a $ param).
- **Helper constants, nested procedures (including #expand macros),
  and even #foreign library bindings
  are declared locally inside the procedure body
  that uses them rather than at file scope.** **[bar]**
  - common; 5 explorers, 5 raw records.
  - Evidence:
    posix.jai:117,226 (a345500f,
    report_and_exit/report_and_cleanup local #expand);
    windows.jai:11-13 (a2563105,
    user32 :: #library,system inside create_window);
    linux.jai:115-118 (a2563105,
    same explorer, to_u16 #expand inside create_window);
    Runtime_Support.jai:487
    (a3e02d2b, llvm_trap #intrinsic declared inside a branch);
    graphs.jai:77-125 (ab147e81, compare_by_* nested in sort_procs);
    how_to/003_booleans.jai:51 (a829edf6, convert nested inside main)
  - Note: Count 5 verified via distinct explorers
    (a345500f, a2563105, a3e02d2b, ab147e81, a829edf6);
    original evidence double-cited a2563105's windows.jai+linux.jai
    and omitted a829edf6
    ('helper procedures freely nested inside other procedures').
- **Compile-time code generation builds source as a string
  (via '#insert -> string',
  '#insert #run gen()', or String_Builder/tprint) and splices it in,
  feeding it to add_build_string for metaprograms.** **[bar]**
  - universal; 5 explorers, 5 raw records.
  - Evidence:
    Command_Line.jai:62-76 (Is_Set :: struct(T){ #insert -> string {...} });
    module.jai:391
    (TOKENS_TO_REPLACE :: #insert #run generate_replacements_array());
    Metaprogram_Plugins.jai:145-149,194 (CODE template, #insert);
    Iprof/instrument.jai:200-201 (tprint source to add_build_string);
    how_to/600_insert.jai:52-65,104
- **Custom iteration is provided by a for_expansion macro with signature
  (container, body: Code,
  flags: For_Flags, iterators: Scope, body_scope: Scope) #expand
  that binds the iterator names with '#scope_bind(iterators)(it, it_index);'
  and splices the loop body with '#insert,scope(body_scope) body;'
  (using '#insert,scope(body_scope) (break=, remove=) body;'
  to remap loop control).** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Bucket_Array.jai:124-143 (a97362573);
    Bit_Array.jai:80-100 (a97362573, same explorer);
    Unicode.jai:119-172 (acafe5d5, utf8_iter, '#if flags & .REVERSE');
    how_to/730_for_expansions.jai:66-76,238-258,329 (ab74d446);
    Hash_Table.jai:150-166 (a22fe048, #scope_bind(iterators)(it,
    it_index) + #insert,scope(body_scope) (remove=...)
    body)
  - Note: Count 4 verified via four distinct explorers
    (a97362573, acafe5d5, ab74d446, a22fe048);
    original evidence double-cited a97362573's Bucket_Array+Bit_Array
    and omitted a22fe048.
    ab74d446 adds that unsupported For_Flags are rejected with #assert.
- **#if conditionally includes or excludes struct fields,
  so a struct's field set varies by compile-time configuration.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    module.jai:75-86 (Map_File_Info with #if fields);
    Table:129-145 (#if COUNT_COLLISIONS adds fields);
    Thread/primitives.jai:15 (#if LOAD_THREAD_GROUP worker_info field);
    Iprof/runtime.jai:21-25,68-72 (#if MANUAL_MODE / #if DO_HISTORY)
- **Struct subtyping is expressed with '#as using base : Base_Type;'
  as the first member of the derived struct.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Compiler.jai:590-592 (#as using base : Code_Node;
    then kind = .PROCEDURE_CALL);
    button.jai:512 (#as using widget: Active_Widget);
    Check/bindings.jai:171-221 (every Mangled_Type_Info_* variant);
    Example_Plugin.jai:13-17 (#as using base: Metaprogram_Plugin)
  - Note: a2dadb5a:
    the #as using line is immediately followed by overriding the kind constant.
- **Notes ('@Tag' after a declaration) serve
  as machine-readable metadata inspected by metaprograms —
  marking procedure roles
  and expressing user opt-outs checked by note text.** **[bar]**
  - common; 4 explorers, 4 raw records.
  - Evidence:
    String/module.jai:771 (@ScanLike);
    Check/module.jai:204,213 (@PrintLike);
    Atomics.jai:112 (@NoProfile);
    Iprof/instrument.jai:88-91 (NoProfile note check via it.text)
- **Module-wide/per-thread state is added
  to the Context with '#add_context' and accessed through 'context'.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Deep_Copy.jai:36-41 (#add_context deep_copy_depth: int);
    windows.jai:54 (#add_context input_handler: struct);
    Simp/immediate.jai:24 (#add_context simp: *Immediate_State);
    module.jai:2148-2150 (#add_context generator: *Generator)
- **'#bake_arguments' creates specialized procedure variants
  from a more general procedure.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Bit_Array.jai:119-120 (a97362573);
    Check/bindings.jai:137
    (a9d2ac2b, Alloc :: #bake_arguments New(initialize = false));
    Gamepad/example.jai:37 (ac40bd4a, formatFloat);
    (a8bc3b78, #bake_arguments creates specialized variants)
  - Note: Count 4 verified via distinct explorers
    (a97362573, a9d2ac2b, ac40bd4a, a8bc3b78);
    original evidence listed only three lines.
- **Generic procedures are written with implicit polymorphism:
  type parameters marked '$T' (arg: $T), or '$T: Type'
  when the type value itself must be compile-time known.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    how_to/003_booleans.jai:51 (convert :: (arg: $T));
    how_to/008_types.jai:183 (multiplier :: ($T: Type));
    Sort.jai:4 (quick_sort :: (array: [] $T, f:(T,T)->$R));
    Reflection.jai:141 ($T/$type polymorphic values)
- **Polymorphic type parameters are constrained structurally
  with '$T/interface SomeStruct' duck-typing.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Random.jai:116 ($T/interface Some_Big_Time_Value);
    Math/module.jai:923,956 ($T/interface AnyMatrix3);
    module.jai:696 (darken :: (color: $T/interface VBase3, t: float))
- **Structs are parameterized with Type
  and tuning-constant parameters carrying defaults (e.g. 'struct (Key_Type:
  Type, LOAD_FACTOR_PERCENT: u32 = 70)', 'struct (User_Data: Type = void)'),
  and may contain nested type aliases.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Table:103-108 (struct (Key_Type: Type, ..., LOAD_FACTOR_PERCENT: u32 = 70));
    module.jai:37-38 (File_Watcher :: struct (User_Data: Type = void) { ... });
    Relative_Pointers.jai (struct (Storage_Type: Type))
- **'using' on an enum declaration flattens its members into the enclosing scope
  so (often C-derived) constant names are usable unqualified
  (including 'using,except(X)').** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Linux/io_uring.jai:41-49 (using Some_Flags :: enum_flags uN {...});
    Input/windows.jai:864 (using,except(END) Key_Code);
    Gamepad/evdev.jai:6,19,50
  - Note: a506de62: bit values written
    '1 << n' with masks/combos defined inside the enum body.
- **Array/table sizes and counts are derived at compile time
  with '#run enum_highest_value(EnumType) + 1'.** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Input/module.jai:232
    (NUM_BUTTON_STATES :: #run enum_highest_value(Key_Code) + 1);
    themes.jai:171 (THEME_COUNT :: #run enum_highest_value(...));
    pathing.jai:29
    (NUM_STRAFE_TYPES :: #run enum_highest_value(Strafe_Type) + 1)
- **General wrap-a-call macros take a 'Code' parameter
  and splice it into the macro body with '#insert' (e.g. repeat_if_interrupted,
  one_time_init).** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    posix.jai:22-32 (repeat_if_interrupted :: (call:
    Code) -> s64 #expand { result := #insert call; });
    Runtime_Support.jai:494-525
    (one_time_init :: (..., to_insert: Code) #expand { #insert to_insert; })
- **The build itself is written as a #run metaprogram
  (#run main() / #run { ... }) that sets build options,
  drives compiler workspaces,
  and runs a compiler_wait_for_message loop.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    first.jai:20-205 (a5b98692, #run { set_build_options_dc(...)
    ... });
    module_info.jai:342 (a8bc3b78, #run main() with set_build_options_dc);
    self_inspect.jai:34 (a8bc3b78,
    same explorer, #run self_inspect() with empty main)
- **Polymorphic type parameters are restricted
  to an explicit set with a type-list constraint
  ('$T/.[string, u8]') or a named type set ('$T/MyVectors').** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    String/module.jai:1233 (split :: (s: string, separator: $T/.[string, u8]));
    Math/module.jai:48 ($T/.[s64,s32,s16,s8], $T/MyVectors)
- **Procedures operating on a struct take the receiver as 'using'
  (e.g. '(using radix:
  *RadixSort)') so its fields are accessed unqualified in the body.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    RadixSort.jai:31,35,50 (using radix: *RadixSort);
    module.jai:167,191,275 (using watcher: *File_Watcher)
- **In-file test procedures are tagged with the '@test' note.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence: String/module.jai:1558 (} @test);
    RadixSort.jai:177 (} @test)
- **Size/CPU-generic routines provide an '#if CPU == .X64' fast path with inline
  '#asm' plus a portable 'else' fallback loop.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Bit_Operations.jai:6-28,68-94 (byte_swap, bit_scan_forward;
    @Speed: Slow fallback at :17,87);
    Int128.jai:70-91 / Apollo_Time.jai:325-338
    (#if CPU==.X64 { #asm } else {...})
- **Comparator/predicate procedures are passed
  as plain procedure-value parameters;
  optional ones default to null and are gated with '#if compare'.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Array.jai:158 ($compare: (T,T)->bool = null with #if compare);
    Sort.jai:4 (f: (T,T)->$R comparator parameter)
- **Macros are named in Capitalized/PascalCase
  (like C macros: CheckInit, Clamp, Remap_Context)
  to distinguish them from the snake_case procedure they wrap.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Simp/immediate.jai:349-377 (CheckInit, CheckSpace);
    Remap_Context.jai:20-27 (Remap_Context #expand next to remap_context proc)
- **'#placeholder' plus
  '#insert'/'#poke_name' wires compile-time-computed constants
  and strings into a module.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Metaprogram_Plugins.jai:193,196 (#placeholder PLUGIN_INIT_STRING;
    #insert PLUGIN_INIT_STRING);
    Iprof/instrument.jai:200 (#poke_name);
    Iprof/runtime.jai:1092 (#placeholder _init_zone_names)
- **Feature toggles are file-scope constant bools
  (e.g. 'STORE_MAPPED_FILENAMES :: false;', 'USE_MAP_FILE :: (OS == .WINDOWS)',
  'USE_SIMD :: false;') gated with '#if'.** **[bar]**
  - common; 2 explorers, 2 raw records.
  - Evidence:
    module.jai (STORE_MAPPED_FILENAMES :: false;
    USE_MAP_FILE :: (OS==.WINDOWS));
    Jai_Lexer/module.jai:9 (USE_SIMD :: false);
    Check/bindings.jai:1 (DEBUG_BINDINGS :: false)
- **A procedure binds the concrete instantiation of a polymorphic struct
  via a '*$T/StructName' parameter
  so it can access members through T (T.Member).**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    module.jai:73 (init :: (watcher:
    *$T/File_Watcher, callback: T.File_Watcher_Callback, ...))
- **Performance directives are attached inline at the tightest scope:
  '#no_aoc' on procedure headers, 'for ... #no_abc #no_aoc' on hot loops,
  and the 'inline' keyword at call sites.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Random.jai:9,152 (#no_aoc headers);
    Hash.jai:38,49 (for 0..size-1 #no_abc #no_aoc);
    Hash.jai:53,127 (inline sdbm_hash at call site)
- **Per-type flag/kind enums are nested inside the struct they describe
  (as struct members) rather than declared at top level,
  with enum members carrying explicit hex values.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Compiler.jai:464-539 (Code_Node.Kind);
    Compiler.jai:613-619 (Code_Procedure_Call.Flags);
    Compiler.jai:700-722 (flags 0x1..0x20_0000 with _ separators)
- **Optional integration points are detected at compile time
  with '#if #exists(...)' or '#if #run some_check()'
  (scanning type_info(#Context)), falling back to a default when absent.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    windows.jai:187-191 (#if #exists(context.input_handler.window_proc,...)
    else DefWindowProcW);
    macos.jai:23,221-241 (#if #run macos_create_app_delegate_exists();
    type_info(#Context) scan)
- **Simple aliases are made by binding a constant directly to another procedure
  ('get_error_value :: Windows.GetLastError;') rather than writing a wrapper.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence:
    System.jai:148,188 (get_error_value :: Windows.GetLastError;
    / :: errno;)
- **A struct is used as a namespace holding both configuration globals
  and nested procedures (accessed via 'using Struct').**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Project_Generator.jai:243-422 (Project_Generator :: struct { reset :: () {
    using Project_Generator; ... } })
- **Illustrative or disabled example code is kept compilable-looking under
  '#if false { ... }' or as commented-out lines with an invitation to uncomment,
  rather than deleted.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence:
    010_calling_procedures.jai:332 (#if false {);
    013_enums.jai:259-261 (// Uncomment the specified tag);
    011_context.jai:311-314
- **Plugin-style extensibility uses nullable procedure-pointer hooks checked
  before calling ('if it.message it.message(...)') and anonymous struct literals
  '{field=value}' for option sets.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Example_Plugin.jai:24-30;
    Default_Metaprogram.jai:395
    (set_build_options_dc(.{do_output=false, write_added_strings=false}))
  - Note: how_to now teaches the dot-less `{` and `[` for untyped literals,
    e.g. set_build_options_dc({do_output=false})
    at how_to/400_workspaces.jai:280.
- **Compiler syntax tree types use `Code_` names,
  such as `Code_Struct`, `Code_If`, and `Code_Directive_Import`.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    `Compiler/Compiler.jai:958,1248,1321`.
    `Code_Directive_Place` disappeared with `#place` (`CHANGELOG.txt:749`).
- **'#code { ... }' blocks are passed to AST visitor/traversal procedures.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    Codex/metrics.jai:13 (visit_pre_and_postorder(tc.expression, #code {...}))
- **'#procedure_of_call' is used to disambiguate overloaded procedures.**
  - common; 1 explorer, 1 raw record.
  - Evidence: module.jai:383-389 (#procedure_of_call)
- **'#overlay(packed)' provides union-like packing of struct fields.**
  - common; 1 explorer, 1 raw record.
  - Evidence: module.jai:156 (#overlay(packed) using unpacked: struct {...})
- **Static lookup tables use typed arrays of struct literals,
  as in `Type.[{...}, {...}]`.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    windows.jai:825 (vk_to_key_code_array :: Vk_To_Key_Code.[ .{VK_LBUTTON,
    MOUSE_BUTTON_LEFT}, ... ])
  - Note: how_to now teaches the dot-less `{` and `[` for untyped literals.
- **'#this' refers to / recurses into the enclosing procedure.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence: Shared_Memory_Channel/module.jai:274 (#this)
- **Generic dispatch is done
  by providing multiple type-specific procedure overloads
  (matched by argument type) rather than a single generic dispatcher.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    RadixSort.jai:65,74,83 (three 'sort ::' overloads for *u32/*u64/*float)
- **`$$` makes a parameter optionally constant.
  Test it with `is_constant`.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence:
    `String/module.jai:780-781`,
    `how_to/551_things_that_are_constant.jai:20-35`.
- **Directory-tree recursion is done with a local nested
  'visitor' procedure plus a typed user_data struct passed
  through a polymorphic visit_files ('user_data: $T'), rather than closures.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    module.jai:49-79 (Args struct;
    visitor :: (info: *File_Visit_Info, args: *Args));
    os/posix.jai:60 (user_data: $T)
- **No-op dummy macros are declared so their call sites can be
  used throughout user code without #if-guarding each call.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    module.jai:63-65 (dummy this_allocation_is_not_a_leak macros; comment
    'so it can be used throughout the user-level code without #iffing it')
- **'#char "x"' literals are used for character constants.**
  - common; 1 explorer, 1 raw record.
  - Evidence: convert.jai:80 (#char ",")
- **'xx' is used for casual/implicit casts.**
  - common; 1 explorer, 1 raw record.
  - Evidence: generate_keys.jai:36 (random_get() % xx lines.count)
- **#c_call callbacks immediately 'push_context' a Jai context smuggled
  through the callback's user-data pointer.**
  - common; 1 explorer, 1 raw record.
  - Evidence:
    restart.jai:110-112 (#c_call { _ctx := cast(*#Context) client_data;
    push_context _ctx.* {})
- **Old C-style APIs are kept alive with '#deprecated' messages
  and cast-based aliases (e.g. 'EPOLL_CTL_ADD :: cast(s32) Epoll_Ctl.ADD').**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Linux/epoll.jai:49
    (epoll_ctl ... #deprecated "Use the variant that takes Epoll_Ctl");
    Linux/epoll.jai:9-12 (EPOLL_CTL_ADD :: cast(s32) Epoll_Ctl.ADD)
- **An init macro (e.g. CheckInit)
  is called at the top of every public entry point
  so no explicit user-called init function is needed.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    Simp/immediate.jai:349-362
    (CheckInit :: () -> Scope #expand { if !context.simp per_thread_init();
    ... });
    module.jai:155,178,206,224 (using CheckInit();
    at top of #scope_export procs)
- **Some macros add `#no_debug` to `#expand`.
  See the count under anti-conventions.**
  - common; 1 explorer, 1 raw record.
  - Evidence: module.jai:63-65 (#expand #no_debug on dummy macros)
- **Operator overloads
  (e.g. 'operator[]') are provided for ergonomic element access on structs.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    RadixSort.jai:56 (operator[] :: (using radix: RadixSort, i: int) -> u32)
- **Type variables are declared as specifically as possible —
  put '$' on the most-specific argument position ('array: *[..] $T, item: T',
  not '$T' for the whole thing) so type errors surface at the call site;
  stated explicitly as good practice.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    100:664-770 (type_variable_hygiene:
    'It's good practice to declare your type variables so that they
    are as specific as possible.');
    100:150 (array_add :: (array: *[..] $T, item: T))

## Documentation

24 distinct conventions; 18 meet the promotion bar.

- **TODOs and known issues are flagged in comments with capitalized @-tag words
  (@Cleanup, @Speed, @Incomplete,
  @Robustness, @Hack, @Temporary, @ToDo, @Volatile, @Copypasta, @Leak, etc.)
  instead of a plain 'TODO';
  the bare '@@' serves as an informal shorthand marker and tags occasionally
  carry an author handle (e.g. '@todo @abner').** **[bar]**
  - universal; 47 explorers, 47 raw records.
  - Evidence:
    Print.jai:565 '@Speed:', :1110 '@Robustness:';
    String/module.jai:869 '// This is SO SLOW! @Cleanup.';
    Command_Line.jai:56-61 '@Incomplete:', :270 '@Lazy:';
    Compiler.jai:1912 '@Incomplete:', :541 '@Cleanup:';
    Math/module.jai:84 '@Speed:', :274
    '@Incomplete:' (20 @-tag uses, zero TODOs);
    Reflection.jai:45 '// @@ Allow strings in single quotes?';
    Sort.jai:1-3 '// @Speed:', RadixSort.jai:90 '// @@';
    module_info.jai:65 '@todo @abner'
  - Note: Near-universal across modules and how_to files.
    Two divergences: how_to/006
    (explorer a829edf) uses 'XXX Incomplete:' rather than the @-tag form,
    and Vulkan_Render (explorer a44bf8a) uses plain
    'TODO:' as its main task marker with only occasional @-tags.
    Verified: 50 total explorers minus 3 with no @-tag
    (a337d464, a5b99cf9, a829edf6) = 47.
- **Substantive design-decision and rationale comments are signed
  and dated by their author (e.g. '-jblow, 1 June 2022', '-rluba, 2023-02-23',
  '-abner 9/29/19'), often recording rejected alternatives.** **[bar]**
  - universal; 34 explorers, 34 raw records.
  - Evidence:
    String_Builder.jai:69 '-jblow, 1 June 2022';
    Array.jai:23 '-jblow, 20 July 2019';
    Compiler.jai:150-153 '-jblow, 28 January 2021';
    posix.jai:3-16 '-rluba, 2023-02-23';
    Simple_String.jai:45 '-jblow, 25 April 2018';
    Hash.jai:28 '-jblow, 4 March 2022';
    Thread/primitives.jai:295-298 '-rluba, 2023-03-13';
    module_info.jai:283-286 '-abner 9/29/19'
  - Note: 'universal' is the strongest member claim,
    but it rides on bundled tag+signature rules;
    several standalone descriptions rate signing as 'common'/'sometimes'.
    Date format varies: '-jblow, DD Month YYYY' vs ISO '-rluba, YYYY-MM-DD'.
    Count is not inflated;
    a full recount finds at least 34
    (a borderline 35th cites only rare signing).
    acafe5d5's file-top attribution header is correctly routed
    to the provenance rule, not here.
- **Source files open with a leading comment
  (// block or /* */ block) documenting the file —
  ranging from a one-line purpose statement
  to a multi-page design essay covering rationale, tradeoffs,
  history, usage examples, and pointers to alternative modules.** **[bar]**
  - universal; 25 explorers, 25 raw records.
  - Evidence:
    String_Builder.jai:1-18 header block;
    Command_Line.jai:1-54 header with code examples;
    Apollo_Time.jai:1-205 /* */ header with 'Frequently Asked Questions';
    Pool.jai:1-57;
    Flat_Pool.jai:1-82;
    Overwriting_Allocator/module.jai:1-27
    (points to modules/Unmapping_Allocator);
    Simp/module.jai:1-33 design essay;
    how_to/200_memory_management.jai:1-722 numbered-section essay;
    convert_to_csv.jai:1-9 'A dumb program...'
  - Note: Covers both terse module-purpose headers
    and long opinionated design essays;
    how_to tutorial files use the same /* */-essay-at-top form.
    Tone is often casual/self-deprecating
    ('Super low-effort.', 'Nothing rocket-sciencey is happening here.').
    Distinct from the top-of-file API-catalogue rule, which is kept separate.
- **Colon-prefixed PascalCase anchors
  (':NamedTag', e.g. ':PipeForkRace:', ':AllocatorAfterFork:')
  are placed in comments to cross-reference related code sites,
  sometimes across different files.** **[bar]**
  - universal; 18 explorers, 18 raw records.
  - Evidence:
    os/posix.jai:178 ':DontImportAllOfPosix';
    Compiler.jai:604 ':LeaveEmpty', :1698 ':TypeTableElsewhereHack';
    posix.jai:4,72,82,151,166,393 ':PipeForkRace:';
    Default_Allocator/module.jai:100 ':AllocatorAfterFork:';
    Jai_Lexer/module.jai:412 ':IdentTooLong';
    texture_format.jai:110 ':NoErrorOnZero';
    module.jai:238 ':32BitSupport';
    Gamepad ':GamepadThereCanBeOnlyOne'
- **Comments are conversational and candid —
  first-person, opinionated prose that openly discusses tradeoffs,
  admits uncertainty and warts,
  and includes apology or low-effort/self-deprecating asides.** **[bar]**
  - universal; 11 explorers, 11 raw records.
  - Evidence:
    Unicode.jai:113
    'We did this as a fun experiment, but maybe it's not worth using.';
    Compiler.jai:197-198 'But maybe that is a better name!';
    Bit_Operations.jai:97-101 '@Travesty ...';
    RadixSort.jai:5-9 'We apologize for the mildly messy code...';
    invaders.jai:224-231 'You might think, "hey, we can auto-generate..."';
    Preload.jai:388 'I dunno man!';
    Base64.jai:46-48 'Sad.';
    Runtime_Support.jai:33 'This is of course a horrible hack.'
  - Note: Count is conservative and not inflated;
    more than 11 explorers describe conversational tone,
    but several frame it as grammatical-sentence form
    (see the separate full-sentence rule) rather than candor/opinion.
- **A plain '//' comment placed directly above a procedure
  or declaration documents its behavior, contract, per-return-value cases,
  caveats, or naming rationale (per-declaration doc comment).** **[bar]**
  - common; 7 explorers, 7 raw records.
  - Evidence:
    unix.jai:68-72 file_read return-case doc;
    windows.jai:76-84;
    System.jai:87-89, 285 allocation/ownership contract;
    Thread/thread_group.jai:193-195
    '// init() initializes your Thread_Group...';
    Math/module.jai:150-155 naming rationale ('fmod_cycling');
    Compiler.jai:66-69 preceding // block;
    Debug/module.jai:133,146,159 '// Returns true if...';
    Default_Metaprogram.jai:17-21
  - Note: Coexists with the top-of-file API-catalogue convention;
    different files favor one or the other placement.
    Seven distinct: ad8f0aa4,
    a82121e9, a2032877, ac0511d8, a2dadb5a, a4af66cc, adcde8d4.
- **Header, section, and block comments are framed by bare
  '//' opener and closer lines (an empty '//' above and below the text),
  including section-divider triples ('//' / '// Title:' / '//').** **[bar]**
  - universal; 7 explorers, 7 raw records.
  - Evidence:
    Check/module.jai:1-6, :25-30 bare-// framed header;
    Compiler.jai:337-357 block framed by blank //;
    Default_Metaprogram.jai:17-21 framed block;
    Keymap/module.jai:388-399 framed '//' block;
    codex_view/src/main.jai:57-59 '//'/'// Title:'/'//' divider;
    code_type.jai:1-4,14-19 bare '//' framing;
    Rewrite.jai:1-36 //-framed header
  - Note: Seven distinct:
    a9d2ac2b, a2dadb5a, a4af66cc, acbd4eb5, ab147e81, a2907ae8, a44bf8a3.
- **Attributed inline remarks use the form
  'NOTE(Name):' to credit the author of a specific comment.** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    Simp/module.jai:35 'NOTE(Charles):';
    File/android.jai:20 'NOTE(Charles):',
    Window_Creation/android.jai:99 (second explorer);
    invaders/first.jai:65 'NOTE(Charles):';
    button.jai:256 'NOTE(Charles):';
    posix.jai:30 'NOTE(Charles):'
  - Note: A minor, occasional attribution form;
    the 'universal' figure is inherited
    from members' bundled comment-convention rules,
    not from the NOTE() form itself.
    Attributed almost exclusively to 'Charles'.
    Six distinct explorers:
    ad8f0aa4, a2563105, aadea9f9, a3efa7d2, a5d74a96, a5b98692.
- **Struct fields are documented with trailing same-line
  '//' comments (frequently column-aligned) stating the field's meaning
  or when it is valid.** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    Compiler.jai:168-188 field trailing comments;
    Apollo_Time.jai:260-262 '// 0-11.
    Use as an index to a month name array...';
    Default_Allocator Span struct :297-322 aligned trailing comments;
    Input/module.jai:180-196 'utf32: u32;  // If TEXT_INPUT.';
    Thread_Group struct :113-119 per-field trailing comments;
    Preload.jai:396 '// Signed so that if we do for 0..count-1 it works...'
- **A running to-do / known-issues list is kept
  as a plain comment block near the top of the (main) file,
  one item per line.** **[bar]**
  - universal; 6 explorers, 6 raw records.
  - Evidence:
    Command_Line.jai:56-61 grouped '@Incomplete:' lines near top;
    Program_Print/module.jai:1-33 'Messy notes for future work' bug list;
    codex_view/src/main.jai:1-17 '// To-Do List:' block;
    module_info.jai:36-54 '// TODO:' dashed list;
    module.jai:1-27 header '@ToDo:' list
  - Note: Six distinct: aff7420b,
    ac32dd36, ab147e81, a8bc3b78, a3efa7d2, a87f85b2.
- **A module's public API
  is documented in a comment block at the TOP of the module file —
  a catalogue of routine signatures and/or concrete usage examples —
  rather than via per-procedure doc comments.** **[bar]**
  - universal; 5 explorers, 5 raw records.
  - Evidence:
    String/module.jai:1-409 routine catalogue with signatures + examples;
    Command_Line.jai:1-54 usage examples;
    Debug/module.jai:14-44 API listed as call examples;
    Clipboard/module.jai:1-13 API doc block with aligned signatures;
    Program_Print/module.jai:1-33 usage notes + bug list
- **Comments are written as full, capitalized, punctuated sentences
  (ending in periods).** **[bar]**
  - universal; 5 explorers, 5 raw records.
  - Evidence:
    how_to/006_structs.jai:5-106 /* */ essay in full sentences;
    how_to/019_looping.jai:45,59,86 sentence comments;
    how_to/080:31-35 '// These are your normal mutable variables.';
    how_to/044_using_advanced/main.jai:1-12;
    how_to/100:70, 120:141 full-sentence comments (ab024457)
  - Note: Observed specifically across the /opt/jai/how_to tutorial files;
    module code comments are more terse.
    Five distinct: a829edf6, a8c0ac3c, a337d464, a974fc08, ab024457.
- **Superseded, alternative,
  or not-yet-working code is kept as commented-out blocks in place
  (often the original C/C++ from a port) rather than deleted,
  sometimes with a note on when it might be revived.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    unix.jai:221-241
    ('If we want recursive creation we can make the below stuff work.');
    windows.jai:346-359 commented block;
    IntroSort.jai:100-136 commented C++ heapsort templates;
    macos.jai:163-187 '// Old code for pre OS 10.7:';
    Simp/module.jai:89-134 commented-out #if block ('@Bug!
    This triggers an assertion in the compiler')
  - Note: Contrasts with the CHANGELOG convention
    of deleting stale/incorrect comments during maintenance.
    Four distinct: ad8f0aa4, aa226860, a2563105, a5d74a96.
- **Explanatory comments trail the code on the same line
  (roughly two spaces after) to explain that specific statement.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    Bucket_Array.jai:27
    'slot_index:   s32;  // Signed because we do a trick where we
    set it to -1.';
    how_to/019_looping.jai:45,59,86 trailing comments;
    how_to/080:31-35 trailing '// These are your normal mutable variables.';
    how_to/042_using.jai:108 '// This will be a pointer.'
  - Note: Distinct from the struct-field trailing-comment convention:
    here the target is an arbitrary code statement.
    Four distinct: a97362573, a8c0ac3c, a337d464, a974fc08.
- **Ported or generated third-party code carries a provenance header
  (original authors, reference URLs, port origin, or the regeneration command)
  and retains its original block-comment documentation;
  retained legacy names get compatibility notes explaining why.** **[bar]**
  - universal; 4 explorers, 4 raw records.
  - Evidence:
    RadixSort.jai:1-3 Terdiman/Herf URLs;
    IntroSort.jai:1-12 Witness port + wikipedia links;
    cephes.jai:1-6,10-62 original C block-comments + provenance;
    POSIX/module.jai:1-7,20-21 purpose + regeneration command;
    md5.jai:1-5 Author/Date header;
    Base64.jai:1 attribution;
    io_uring.jai:1-7,148 (@note @bryce, @header linux/fs.h)
  - Note: Four distinct: aa226860, ac0511d8, a506de62, acafe5d5.
- **Procedure-level annotation notes are attached AFTER the closing brace
  of the procedure ('} @test', '} @PrintLike', '} @NoProfile').** **[bar]**
  - universal; 3 explorers, 3 raw records.
  - Evidence:
    Print.jai:333 '} @PrintLike';
    tests.jai:17/271/367 '} @test';
    Math/module.jai:42,392 '@NoProfile' after brace
  - Note: The specific after-brace placement is common;
    the 'universal' rating is inherited
    from the members' broader bundled tag rules.
    Three distinct: a61b3372, af4063e8, ac0511d8.
- **Runnable example/usage code is kept in-file —
  inside '#if 0 { ... }' blocks, an exported 'example' proc
  with tutorial comments, or a commented-out example 'main()'.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Pool.jai:22-57 '#if 0 { example_usage :: () {...} }';
    Flat_Pool.jai:33-82 'example :: () {...}';
    Relative_Pointers.jai:39-65 commented-out example main()
- **Documentation is written as plain '//' or '/* */' prose;
  no structured/formal doc-comment markup
  (Javadoc/Doxygen-style syntax) is used.** **[bar]**
  - universal; 2 explorers, 2 raw records.
  - Evidence:
    Command_Line.jai:1-54
    (conversational header, 'no structured doc-comment markup exists');
    Simp/module.jai and immediate.jai (design prose, not doc-comment syntax)
  - Note: Corroborated obliquely by records noting docs are given
    'rather than formal/per-procedure doc comments'
    (Program_Print, Debug modules).
    Two distinct: aff7420b, a5d74a96.
- **Config/theme struct fields declare inline
  ':=' defaults with trailing same-line comments explaining units and semantics
  (so the zero-arg struct is fully usable);
  a 'using'-inheriting struct overrides parent defaults with plain '='
  instead of ':='.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    button.jai:487-490
    'press_duration := 0.7; // The flash when you press the button.';
    themes.jai:25-30 roundedness comments;
    checkbox.jai:174-181
    'surface_color = .{.55,...}' (plain '=' overriding Button_Theme)
  - Note: Overlaps the trailing-field-comment convention
    but its distinctive claim
    is the documented-defaults / ':=' vs '=' override pattern;
    observed only in the GUI theme code.
- **Tests live in the same source file
  as the code, written as a callable procedure of plain asserts tagged '@test',
  with (sometimes commented-out) compile-time '#run' invocation lines.**
  - occasional; 1 explorer, 1 raw record.
  - Evidence:
    String/module.jai:1395-1558
    'string_tests :: () { assert(join(...) == ...); } @test';
    :963-970 commented '#run test_normalize("\r\n", "\n");'
  - Note: The separate '@test-after-brace' convention corroborates
    that test procedures exist in tests.jai files (Int128/Math),
    but those records assert the note-placement, not in-file co-location.
- **Prose documentation (README, CHANGELOG) is conversational and first-person,
  explains rationale and tradeoffs at length,
  credits external contributors in parentheses
  ('(Reported by Conor Petersen)'), and tolerates humor.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    README.txt:6-8,60-63;
    CHANGELOG.txt:660-678;
    CHANGELOG.txt:737 '(Reported by Conor Petersen)';
    CHANGELOG.txt:749 'as foretold in the prophecy of beta 0.2.021'
- **CHANGELOG entries are grouped under
  'modules/<Name>:' headings with 4-space-indented lines each starting
  with an imperative/past-tense verb (Fixed/Added/Removed/Renamed/Changed);
  compiler-wide changes sit unindented at top level;
  stale or incorrect code comments are deleted as part of normal maintenance.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    CHANGELOG.txt:572-580, 635-655 (structure);
    CHANGELOG.txt:596 'Remove outdated comment';
    CHANGELOG.txt:696 'Removed inappropriate/incorrect comments about NaN'
- **As a teaching device,
  intentionally-broken example lines are left commented out
  with an instruction to uncomment them plus the expected compiler error text.**
  - universal; 1 explorer, 1 raw record.
  - Evidence:
    how_to 100:70 '// g := square(69.105);    // This will not compile.
    Uncomment it and try!';
    how_to 120:141 '// mistake: Holder;  // Uncomment this to see Error:
    Attempt to use polymorphic struct...'
  - Note: Specific to the how_to tutorial files.
- **All-caps 'WARNING:' hazard callouts appear inline in comments
  to flag dangerous or untested code.**
  - common; 1 explorer, 1 raw record.
  - Evidence: PCG.jai:14 'WARNING: This module is untested'
  - Note: Also observed at posix.jai:103
    'WARNING: DO NOT ALLOCATE ... @Stability'
    (cited by another explorer whose rule framed it
    as an @Stability tag rather than a WARNING convention).

---

Totals: 237 distinct conventions across 8 topics;
146 meet the promotion bar.
See `conventions.jai` for the promoted core.
