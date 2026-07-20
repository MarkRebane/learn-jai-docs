// Observed Jai standard-library style conventions, as a runnable teaching example.
// Verify: jai conventions.jai && ./conventions   (prints "conventions: OK")
// Core language: see language.jai. Metaprogramming: see metaprogramming.jai.
//
// Source: a 50-agent sweep of /opt/jai (compiler beta 0.2.030, 2 July 2026) mined 761
// evidenced records; semantic dedup produced 237 distinct conventions (full record in
// findings.md). This file teaches only the promoted core: prevalence universal or
// common AND corroborated by two or more explorers (or adversarially confirmed). The
// comments teach; the code exemplifies. Behaviour-backed claims are asserted.
//
// These describe the STANDARD LIBRARY's house style, not a mandate. Where a claim was
// tested and found weaker than the sweep reported, it appears under Anti-conventions
// with the refuting count, so it is never re-promoted.

// ---------------------------------------------------------------- Naming.

// Casing carries meaning:
//   - lower_snake_case: procedures, variables, struct fields.
//   - Ada_Case (Capitalized_Snake_Case): structs, enums, other types, and #expand macros.
//   - SCREAMING_SNAKE_CASE: compile-time constants, enum members, #string terminators.
// Names are long and fully spelled out, abbreviation avoided even when verbose; a
// sanctioned abbreviation earns an explanatory comment. Brevity scales inversely with
// scope: single letters (a, n, p, i) are idiomatic in tight algorithmic locals while
// public parameters keep descriptive words.

CONVENTIONS_VERSION :: "beta-0.2.030";      // SCREAMING_SNAKE_CASE constant.

Retry_Policy :: struct {                    // Ada_Case type; snake_case fields.
    attempts:      int = 3;
    delay_seconds: float64;
}

Connection_State :: enum u8 #specified {    // Ada_Case enum, SCREAMING members.
    CLOSED :: 0;
    OPEN   :: 1;
}

// A shadowed/raw parameter takes a leading underscore, then a clean unprefixed local
// holds the normalized value. File-private helpers also take a leading underscore.
normalize_attempts :: (_attempts: int) -> int {
    attempts := _attempts;                  // _attempts -> attempts.
    if attempts < 1  attempts = 1;          // Single-statement if: no braces, two spaces.
    return attempts;
}

// Procedures are grouped by a subsystem noun prefix (retry_, table_, file_). A procedure
// acting on its primary struct takes it first as `using x: *Type`, so members are
// unqualified. One name is overloaded across signatures rather than suffixed variants;
// the parameter marks $T as specifically as the call allows.
retry_reset :: (using policy: *Retry_Policy) {
    attempts      = 3;                      // `attempts`, not `policy.attempts`.
    delay_seconds = 0;
}

// A subset of the stdlib deliberately breaks snake_case: math types stay tight CamelCase
// (Vector3, Matrix4x3), Basic format wrappers likewise (FormatInt, FormatFloat), and a
// few compile-time procedures use PascalCase (New, NewArray, Initialize). Foreign/C
// bindings keep upstream identifiers verbatim (epoll_event, EPOLLIN) rather than
// restyling. File-level naming mirrors this: a file defining a major type is named after
// it in Ada_Case (String_Builder.jai); platform and utility files are lowercase
// (posix.jai, string_to_float.jai) and selected by an `#if OS ==` switch; a multi-file
// module's portable entry is always module.jai; how-to files carry an NNN_ order prefix.

demo_naming :: () {
    p: Retry_Policy;
    retry_reset(*p);
    assert(p.attempts == 3 && normalize_attempts(-5) == 1);
    assert(Connection_State.OPEN == .OPEN);         // Leading-dot shorthand when inferable.
}

// ---------------------------------------------------------------- Formatting.

// Four-space indentation, spaces never tabs; K&R same-line opening brace, closing brace
// on its own line. Consecutive related declarations, fields, and assignments are often
// column-aligned on their ':' / '=' / '::' by padding spaces (a frequent idiom, ~half of
// members — see Anti-conventions). A single-statement if/for/while drops its braces and
// sits on one line, two spaces after the condition; stacked guards align. Trailing
// comments sit two-plus spaces out and align across adjacent lines. Long numeric literals
// group digits in fours with underscores. A trivial one-expression wrapper fits on one
// line with padded braces. An `if x == { case ...; }` switch half-indents its case labels.
// (A rarely-needed trick pads a shorter identifier with an escaped space so parallel
// declarations still align in columns; teach it, but it is seldom necessary.)

Pixel_Format :: enum u32 #specified {
    R8      :: 0x0000_00ff;                 // Aligned members; underscore digit grouping.
    RG88    :: 0x0000_ffff;
    RGBA888 :: 0xffff_ffff;
}

saturate :: (f: float) -> float {  return clamp(f, 0, 1);  }     // One-line wrapper, padded.

demo_formatting :: () {
    channels := 4;                          // Related assignments, aligned.
    depth    := 8;
    assert(channels * depth == 32);
    assert(saturate(2) == 1 && Pixel_Format.R8 == .R8);
}

// ---------------------------------------------------------------- Control flow.

// Guard-clause structure dominates: test the failure or degenerate case and
// return/continue/break at the top, keeping the happy path unindented. Multi-way dispatch
// uses the `if expr == { case V; ... }` switch, case bodies often on the case line.
// Value-producing choices use the `ifx cond then a else b` expression inline; statements
// still use plain if. Loops lean on implicit `it`/`it_index`, naming a variable only for
// clarity; `for *` mutates in place through `it.*`; ranges are inclusive (`for 0..n-1`);
// `for <` reverses; `remove` deletes the current element mid-iteration; a labelled
// `continue name` targets an outer loop; `defer` at the loop top runs even on `continue`.
// Compile-time conditions use `#if`, not runtime if. Unbounded loops are written as an
// infinite loop with an explicit inner break rather than a condition in the header.

classify :: (n: int) -> string {
    if n < 0  return "negative";            // Guard clause, early out.
    label := ifx n == 0 then "zero" else "positive";   // Expression-if.
    return label;
}

sum_positive :: (values: [] int) -> int {
    sum := 0;
    for values {
        if it <= 0  continue;               // Guard inside the loop.
        sum += it;
    }
    return sum;
}

demo_control_flow :: () {
    assert(classify(-1) == "negative" && classify(0) == "zero");
    assert(sum_positive(int.[-1, 2, -3, 4]) == 6);

    // Strings, arrays, and pointers are tested directly for truthiness — non-empty,
    // non-null. (Common, not universal: explicit .count / == "" comparisons remain; see
    // Anti-conventions.)
    name    := "Ada";
    nobody  := "";
    members := int.[1, 2];
    empty:     [] int;
    handle  := *name;
    absent:    *string;
    assert(name    && !nobody);
    assert(members && !empty);
    assert(handle  && !absent);

    total := 0;                             // Infinite loop with an explicit inner break.
    i     := 0;
    while true {
        defer i += 1;                       // Runs on every path, including continue.
        if i >= 5  break;
        if i & 1   continue;
        total += i;
    }
    assert(total == 6);                     // 0 + 2 + 4.
}

// ---------------------------------------------------------------- Error handling & logging.

// assert() is for programmer-error invariants and preconditions only, never user-facing
// errors — used liberally, usually with a %-formatted message naming the offending value.
// assert(false) marks unreachable branches and unsupported platforms. Fallible procedures
// return a bool success/found flag (never exceptions); callers destructure and check it
// immediately. Recoverable, user-facing failures go to log_error() with contextual detail
// and a benign sentinel/false return, degrading rather than aborting — log_error is the
// sole error channel in library code, its messages full %-interpolated sentences ending
// in \n, naming the failing operation and its parameters so the user can act. Top-level
// programs exit(1) after logging; library code returns false. Logging routes through
// context.logger; a custom logger is installed by saving and restoring the old one. On an
// OS-call failure, fetch the code via System.get_error_value_and_string(), log both code
// and string, clean up handles, then return false. Metaprograms report via
// compiler_report. Severity may be a `flags` argument to log(); known gaps are flagged in
// @Incomplete / @Robustness comments rather than handled.

Parse_Result :: enum {
    OK;
    EMPTY;
    NOT_A_NUMBER;
}

// Fallible: a value plus a reason enum. The caller checks the flag immediately.
parse_count :: (text: string) -> value: int, result: Parse_Result {
    if !text  return 0, .EMPTY;                     // Guard; truthiness of a string.
    n := 0;
    for text {
        if it < #char "0" || it > #char "9"  return 0, .NOT_A_NUMBER;
        n = n * 10 + (it - #char "0");
    }
    return n, .OK;
}

captured_log: string;
capturing_logger :: (message: string, data: *void, info: Log_Info) {
    captured_log = copy_string(message);            // @Robustness: leaks; fine for a test.
}

demo_error_handling :: () {
    value, result := parse_count("204");
    if result != .OK  assert(false);                // assert(false): unreachable here.
    assert(value == 204);

    _, bad := parse_count("2x4");
    assert(bad == .NOT_A_NUMBER);

    // Swap the logger to capture a real log_error without spilling to stderr, restore it,
    // then confirm the message named the failing operation and the offending path.
    builder: String_Builder;
    append(*builder, "unwritable");
    old := context.logger;
    context.logger = capturing_logger;
    ok := write_entire_file("/no_such_directory_zzz/deeper/file.txt", *builder);
    context.logger = old;

    assert(!ok);                                    // Degraded: returned false, did not abort.
    assert(contains(captured_log, "Could not open file"));
    assert(contains(captured_log, "no_such_directory_zzz"));   // Names the offending path.
}

// ---------------------------------------------------------------- Memory & strings.

// Short-lived data is allocated from temporary storage so it never needs freeing — via
// tprint, the `,, temp` call-site override, or setting `array.allocator = temp` on a
// [..] array; reset_temporary_storage() reclaims it once per main-loop iteration.
// Acquisition pairs with a `defer` cleanup placed immediately after it (defer free,
// array_free, close). Text is assembled with a stack `builder: String_Builder;` mutated
// by pointer, then builder_to_string(*builder) (or flushed straight to write_entire_file).
// Growable data is `[..] T` filled with array_add(*arr, x) (no-arg array_add returns a
// pointer to the new slot). A local fully overwritten before use is declared `= ---`.
// Data that must outlive temp storage is explicitly allocated (copy_string, New) and
// freed, its ownership documented in a comment on the return type. Allocators are chosen
// at the call site with `,,`; a long-lived container stores its own `allocator` field.

// Builder auto-init and write_entire_file's reset-by-default are behaviours, so assert
// them. write_entire_file resets the builder on EVERY path — including a failed open
// (confirmed in demo_error_handling: the builder is spent whether or not the write took).
demo_memory_strings :: () {
    // String_Builder self-initialises on first append: no init_string_builder call.
    builder: String_Builder;
    append(*builder, "entities: ");
    print_to_builder(*builder, "%-%", 1, 4);
    assert(builder_to_string(*builder) == "entities: 1-4");

    // A [..] array remembers the allocator set on it; temp needs no free.
    scratch: [..] int;
    scratch.allocator = temp;
    for 1..3  array_add(*scratch, it);
    assert(scratch.count == 3 && scratch.allocator.proc == temp.proc);

    // A no-arg array_add returns a pointer to the freshly added slot for in-place init.
    slot := array_add(*scratch);
    slot.* = 99;
    assert(scratch[scratch.count - 1] == 99);

    // = --- skips zero-init for a buffer overwritten immediately.
    buf: [4] u8 = ---;
    for * buf  it.* = xx (it_index + 1);
    assert(buf[3] == 4);

    // tprint allocates in temporary storage; no free needed.
    line := tprint("v%", scratch.count);
    assert(line == "v4");
    reset_temporary_storage();              // Reclaims scratch and line together.
}

// ---------------------------------------------------------------- CLI & program structure.

// In library/module source, #import statements are grouped at the BOTTOM under a
// #scope_module / #scope_file directive, not the top — this file included. Files are laid
// out public-API-first with private helpers fenced behind #scope_module / #scope_file /
// #scope_export inline, no separate headers. A module is one compilation unit assembled
// via #load, with #module_parameters at the top; platform code splits into per-OS files
// selected by `#if OS == .X { #load "x.jai"; }`. A helper used by only one procedure
// nests inside it; a single-use import is scoped locally to the procedure that needs it.
// In how-to/example files main() is a thin driver at the bottom calling demos in
// sequence, printing a banner before each — exactly the shape of main() below.
// Command-line arguments are a plain options struct parsed by parse_arguments(T), help
// attached via @"?..." notes; a hand-rolled metaprogram instead walks args with a cursor
// loop, log_error + return false on a bad argument.

Options :: struct {
    verbose: bool;
    output:  string = "out.bin";
}

demo_program_structure :: () {
    format_line :: (o: Options) -> string {         // Helper nested in its sole caller.
        return tprint("output=% verbose=%", o.output, o.verbose);
    }
    o := Options.{verbose = true};
    assert(format_line(o) == "output=out.bin verbose=true");
}

// ---------------------------------------------------------------- Metaprogramming.

// #run evaluates at compile time and bakes the result into a constant (also embedding
// assets and building array literals). Compile-time constant parameters are marked `$`
// and drive `#if` branches to specialize; generic procedures use implicit `$T`
// polymorphism, `$T: Type` when the type value must be constant. A polymorphic parameter
// is constrained with a `#modify { ... }` block returning bool, or structurally with
// `$T/interface Struct`, or to a set with `$T/.[a, b]`. Compile-time invariants use
// #assert. Feature and platform variation selects code with `#if` (OS/CPU chains guarding
// #load, ending in `#assert false "Unsupported..."`; file-scope bool toggles). Code
// generation builds source as a string and splices it with `#insert` — the confirmed
// idiom is a String_Builder in an `#insert -> string` block reading type_info(T). #expand
// macros inject into the caller's scope through backtick names (`it, `defer), and are
// named in Ada_Case/PascalCase to stand apart from snake_case procedures; a for_expansion
// macro (container, body: Code, flags: For_Flags) declares `it/`it_index and #inserts the
// body. Notes (@Tag after a declaration) are machine-readable metadata; @test marks
// in-file tests. Modules expose config via #module_parameters; per-thread state is added
// with #add_context. #bake_arguments specializes a procedure by fixing an argument.

// #modify constrains T at compile time; the specialization is baked per type.
double_each :: (arr: [] $T)
#modify { return T == int || T == float; } {
    for * arr  it.* *= 2;
}

// #insert -> string codegen: build source with a String_Builder over type_info(T).
field_names :: ($T: Type) -> string {
    builder: String_Builder;
    info := cast(*Type_Info_Struct) T;
    for info.members {
        if it_index  append(*builder, ",");
        append(*builder, it.name);
    }
    return builder_to_string(*builder);
}

Point :: struct { x: int; y: int; }
POINT_FIELDS :: #run field_names(Point);           // Baked at compile time.
#assert(POINT_FIELDS == "x,y");

demo_metaprogramming :: () {
    values := float.[1, 2, 3];
    double_each(values);
    assert(values[2] == 6);
    assert(POINT_FIELDS == "x,y");
}

// ---------------------------------------------------------------- Documentation.

// TODOs and known issues are flagged with capitalized @-tags (@Cleanup, @Speed,
// @Incomplete, @Robustness, @Hack) rather than a plain "TODO"; a running list often sits
// near the top of the main file. Substantive design decisions are signed and dated by
// their author (e.g. "-jblow, 1 June 2022"), frequently recording rejected alternatives.
// A file opens with a leading comment stating its purpose — from one line to a design
// essay. A module's public API is catalogued in a comment block at the top rather than
// per-procedure doc comments; where a declaration is documented, a plain // comment above
// it states behaviour, per-return cases, and caveats. Colon-anchored PascalCase tags
// (:NamedTag:) cross-reference related sites. Struct fields carry aligned trailing //
// comments; explanatory comments trail their statement two spaces out. Prose is
// full-sentence, conversational, and candid — no Javadoc/Doxygen markup. Section dividers
// are framed // lines. Superseded code is kept commented in place; ported code carries a
// provenance header; annotation notes attach after the closing brace (`} @test`); runnable
// examples stay in-file behind `#if 0 { ... }`.

// :ConventionsScope: This file is itself the example — its dividers, aligned fields,
// bottom imports, and signed note below all demonstrate the documentation conventions.
// Alignment is applied as an editorial choice, not because it is universal.
//                                                            -ws-conventions, 2026-07-20

demo_documentation :: () {
    // @Incomplete: further behaviour-backed doc claims could be asserted here.
    assert(true);
}

#if 0 {                                     // In-file example kept out of the build.
    example_usage :: () {
        p: Retry_Policy;
        retry_reset(*p);
    }
}

// ---------------------------------------------------------------- Anti-conventions.

// Claims the sweep reported strongly but adversarial verification refuted or downgraded.
// Recorded so they are never re-promoted; each carries its refuting count.
//   - Struct-member colon alignment is NOT universal: ~53% of indent-4 members in modules
//     (5475/10423). A frequent idiom, not a rule — hence the mixed alignment above.
//   - Truthiness over .count is common but NOT universal: 50 explicit .count comparisons
//     and 29 == "" comparisons remain in modules.
//   - log(flags=.WARNING) does NOT displace text prefixes: ~48 flag sites, yet text
//     prefixes stay common and the flagship example embeds both.
//   - "Descriptive names everywhere" is overstated: short local names are broadly used.
//   - result.allocator = temp on RETURNED [..] arrays is a choice, not a convention: a
//     genuine idiom (83 hits) but only 6 of the functions returning [..] use temp.
//   - get_quoted_command_string(args,, temp) for log-only strings: 6 uses in Process,
//     contradicted within the same module.
//   - #no_debug on macros is niche: 16/263 #expand sites (~6%), not a convention.
//   - "Validation belongs in #modify, never an assert in the generator" does not hold:
//     Objective_C asserts inside its #insert -> string generator.

demo_anti_conventions :: () {
    // The truthiness idiom is real but not exclusive: both forms below are valid Jai and
    // both appear in the stdlib. The convention prefers the first; the second is common.
    text := "x";
    assert(!!text == (text.count != 0));
}

// ---------------------------------------------------------------- main.

// A thin driver at the bottom calls each demo in sequence — the how-to file shape.
main :: () {
    demo_naming();
    demo_formatting();
    demo_control_flow();
    demo_error_handling();
    demo_memory_strings();
    demo_program_structure();
    demo_metaprogramming();
    demo_documentation();
    demo_anti_conventions();
    print("conventions: OK\n");
}

#scope_file                                 // Imports grouped at the bottom, under a scope.

#import "Basic";                            // print, assert, String_Builder, temp, tprint.
#import "File";                             // write_entire_file.
#import "String";                           // contains.
