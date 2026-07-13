---
name: Jai
filename: learnjai.jai
contributors: []
---

Jai is a systems programming language designed for low-level programming,
fast iteration, and extensive compile-time metaprogramming.

**WARNING**: this document expects you to understand a few basic concepts in computer
science, such as pointers, stack and heap memory, etc. Prior knowledge of C is
recommended.

## Quick overview: Jai compared to C

- Jai keeps direct control over memory layout, pointers, and allocation.
- Declarations use `name : type = value;`; the type or value can often be inferred.
- `::` declares constants and is commonly used for procedures and compile-time values.
- Fixed arrays know their count at compile time; array views and strings carry runtime counts.
- The type system is static and explicit; numeric casts are checked unless you ask otherwise.
- Compile-time execution, reflection, and code generation are central parts of the language.
- Modules are imported with compiler directives such as `#import "Basic";`.
- Build logic is usually written in Jai too, using workspaces and compiler messages.

## Jai language

```jai
// Simple comment.

/* Multi-line comment. */
```

The introductory examples use normal comments. Documentation-generation
conventions are project-specific.

### Hello world.

```jai
// Import Basic, which provides print and many everyday utilities.
#import "Basic";

// Usual hello world.
// syntax: name :: (<arguments>) -> <return-type> { <body> }
// `main` returns void here, so the return type is omitted.
main :: () {
    print("hello world\n");
}
```

### Booleans, integers, and floats.

```jai
// Booleans.
x: bool = true;
y := false;       // Inferred as bool.

print("%\n%\n%\n", x && y, x || y, !x);

// Integers.
one_plus_one: s32 = 1 + 1;
print("1 + 1 = %\n", one_plus_one); // 2

// Floats.
seven_div_three: float32 = 7.0 / 3.0;
print("7.0 / 3.0 = %\n", seven_div_three); // 2.33333325

// Integer types are named by size: u8, u16, u32, u64 and s8, s16, s32, s64.
byte: u8 = 5;
my_int: int = 7; // `int` is an alias for s64.

// Number representation is greatly improved compared to C.
one_billion := 1_000_000_000;         // Decimal; inferred as s64.
binary_mask := 0b1_1111_1111;         // Binary. Ex: network mask.
big_address := 0xFF80_0000_0000_0000; // Hex.    Ex: IPv6 address.

// Jai has no octal literal syntax; write Unix-style permission masks in decimal
// or hexadecimal instead.
permissions := 0x1ED; // 0755 octal.

// Numeric casts are checked by default.
a: u8  = 10;
b: u16 = 300;
a = cast(u8) b; // Runtime error if b is out of range.

// Use `cast,no_check` only when you intentionally want truncation.
a = cast,no_check(u8) b;
```

For arithmetic policies such as wrapping, saturation, or unchecked truncation,
write the policy explicitly or use the relevant library helper. Numeric casts are
checked unless you request otherwise.

### Type variants.

Jai can create new types over existing representations. `#type,distinct` keeps
the representation but prevents accidental non-literal implicit casts, while
`#type,isa` creates a one-way relationship to a base type.

```jai
#import "Basic";

Handle       :: #type,distinct u32;
Filename     :: #type,isa string;
Fully_Pathed :: #type,isa Filename;

open_file :: (name: Filename) {
    print("opening %\n", name);
}

main :: () {
    h: Handle = 1; // Integer literals can initialize the distinct type.

    id: u32 = 42;
    // h = id; // Error: non-literals do not implicitly cast to Handle.
    h = cast(Handle) id;
    print("handle %\n", h);

    name := cast(Filename) "notes.txt";
    path := cast(Fully_Pathed) "/tmp/notes.txt";

    open_file(name);
    open_file(path); // Fully_Pathed implicitly casts to Filename.
}
```

Both forms are useful for stronger domain types without changing memory layout.
Use `#type,distinct` when values should not mix accidentally; use `#type,isa`
when a value should still pass to APIs expecting the base type.

### Arrays.

```jai
// An array has a compile-time element count and stores elements inline.

// 5-byte array with default-initialized content.
array1: [5] u8;

// 5-byte array with defined content.
array2: [5] u8 = .[1, 2, 3, 4, 5];

// 1000-byte array with default-initialized content.
array3: [1000] u8;

// In Jai, array.count gives the length of the array.
// array1.count and array2.count produce 5; array3.count produces 1000.


// Modifying and accessing arrays content.

// Array of 10 32-bit integers.
some_integers: [10] s32;

some_integers[0] = 30; // first element of the array is now 30

x := some_integers[0]; // "x" now equals 30, its type is inferred.
y := some_integers[1]; // "y" is 0 because declarations are default-initialized.

// If the index is known at compile time, out-of-bounds indexing is a compile error.
// z := some_integers[20];

// Runtime indexes are bounds-checked in checking builds too.
i := 20;
// value := some_integers[i]; // Runtime bounds-check failure.
```

### Multidimensional arrays.

```jai
mat4x4: [4] [4] float32 = .[
    .[1, 0, 0, 0],
    .[0, 1, 0, 1],
    .[0, 0, 1, 0],
    .[0, 0, 0, 1],
];

// Access the 2D array then the inner array through indexes.
assert(mat4x4[1][1] == 1.0);

// Here we iterate with for loops.
for row, row_index: mat4x4 {
    for cell, column_index: row {
        // ...
    }
}
```

### Strings.

```jai
// Simple string constant.
greetings := "hello";

print("string: %\n", greetings);

// A Jai string is an array view of u8: it has a count and a data pointer.
// greetings.count == 5
// type_of(greetings[0]) == u8
```

Jai strings are not C strings and are not modeled as sentinel-terminated array
pointers. String literals are zero-terminated for C interop, but the `string`
value itself is a counted view.

### Array views.

```jai
// An array view is a count plus a data pointer.
// It is written as [] T.

array: [5] u8 = .[1, 2, 3, 4, 5];
view: [] u8 = array; // Arrays automatically convert to array views.

print("view.count is %\n", view.count);
// view[10] gives a runtime bounds-check failure.
```

### Pointers.

```jai
// A pointer to a value can be created with unary `*`.
x: s32 = 1;
pointer: *s32 = *x;  // "pointer" points at x.
print("x = %, pointer = %\n", x, pointer);

// Pointer values are accessed and modified with ".*".
if pointer.* == 1 {
    print("x value == %\n", pointer.*);
}

pointer.* = 2;
print("x is now %\n", x);
```

Jai pointer syntax is uniform: `*T` is the pointer type, `*value` takes an
address, and `pointer.*` dereferences. Null pointers are allowed and cast to
false in conditionals.

### Nullable pointers and result flags.

```jai
#import "Basic";

Thing :: struct {
    value: u32;
}

// Use a nullable pointer when absence means "no object".
maybe_thing: *Thing = null;
if maybe_thing {
    print("value: %\n", maybe_thing.value);
}

// For value results, return the value plus an explicit success flag.
maybe_number :: (ok: bool) -> value: u32, found: bool {
    if ok return 42, true;
    return 0, false;
}

value, found := maybe_number(true);
if found print("value: %\n", value);
```

For non-pointer values, model presence with a status flag, enum, or
project-specific result type. This keeps the success path and failure path visible
at the call site.

### Errors.

```jai
#import "Basic";

// Error handling is ordinary control flow.
// A common style is to return a status enum alongside the value.

Read_Status :: enum {
    OK;
    NOT_FOUND;
    PERMISSION_DENIED;
}

read_byte :: (path: string) -> value: u8, status: Read_Status {
    if path.count == 0 return 0, .NOT_FOUND;
    return 42, .OK;
}

handle_read :: () {
    value, status := read_byte("config.bin");
    if status == {
        case .OK;
            print("value: %\n", value);

        case .NOT_FOUND;
            return;

        case .PERMISSION_DENIED;
            assert(false, "permission denied");
    }
}
```

Use explicit return values, status enums, nullable pointers, assertions, or
project-specific error handling. The language keeps these choices visible in the
procedure signature and call-site control flow.

### Control flow.

```jai
// Conditional branching.

if condition {
    // ...
} else {
    // ...
}

// Expression-if, similar to C's ternary operator.
value := ifx condition then x else y;

// Pointers and many basic values can be tested for truthiness.
if maybe_thing {
    print("value: %\n", maybe_thing.value);
} else {
    print("maybe_thing is null\n");
}


// Loops.

// Syntax examples:
//   while condition statement
//
//   for range statement
//   for array statement
//   for value, index: array statement
//   for * array statement

// Note: loops work over arrays, array views, strings, ranges, and more.

// Simple "while" loop.
i := 0;
while i < 10 { i += 1; }

// `defer` is often used for loop-end work that must also happen on continue.
i = 0;
while i < 10 {
    defer i += 1;
    if i & 1  continue;
    print("even: %\n", i);
}

// Simple for loop over a range.
// Jai ranges are inclusive: this visits 0 through 10.
sum := 0;
for i: 0..10 { sum += i; }

// Loop over every item of an array or array view.
items: [5] int = .[1, 2, 3, 4, 5];
for value: items { sum += value; }

// Iterate with an index.
for value, i: items { print("items[%] = %\n", i, value); }

// Iterate with pointers to values when you want to modify the array.
for * items { it.* += 1; }

// Iterate backward.
for < value: items { print("backward: %\n", value); }


// Break and continue are supported.
for value: items {
    if value == 0  continue;
    if value >= 10 break;
    // ...
}
```

Keep control flow explicit: use `if`/`else`, `ifx` for expression selection,
named loops for nested `break` and `continue`, and procedures when a block should
produce a larger value.

### Named loops.

```jai
items := int.[1, 2, 3, 4, 5];

// Named iterators can be used as break/continue targets in nested loops.
for outer: items {
    for inner: items {
        if inner == 2 continue outer;
        if outer + inner >= 7 break outer;
    }
}

// While loops can also be named by binding the condition.
i := 0;
while loop := i < 10 {
    defer i += 1;
    if i == 5 break loop;
}
```

Named loops cover the common nested-loop control-flow case. For value-producing
control flow, use `ifx` for small expressions or a procedure for larger logic.

### If-case.

```jai
// Jai's switch-like form is an `if` with cases.
// Syntax:
//   if value == {
//       case CONSTANT; statements
//       case CONSTANT; statements
//       case;          default_statements
//   }

Status :: enum { SUCCESS; UNEXPECTED; AUTHENTICATION; }
status := Status.UNEXPECTED;

if status == {
    case .SUCCESS;
        print("success\n");

    case .UNEXPECTED;
        print("unexpected\n");

    case .AUTHENTICATION;
        print("authentication\n");

    case;
        print("unknown status\n");
}

// `#through` explicitly falls through to the next case.
if status == {
    case .SUCCESS;        #through;
    case .UNEXPECTED;     print("non-auth status\n");
    case .AUTHENTICATION; print("auth status\n");
}

// `#complete` asks the compiler to check that enum cases are covered.
if #complete status == {
    case .SUCCESS;
    case .UNEXPECTED;
    case .AUTHENTICATION;
    case;
}
```

Jai's `if`/`case` form matches compile-time constants, not arbitrary range
patterns. Use normal `if`/`else if` branches for ranges and other predicates.

### Structures.

```jai
#import "Basic";

// Structure containing a single value.
Full :: struct {
    number: u16;
}

// Structs are stored in declared member order. Field order and alignment
// determine any padding, so binary layouts should be arranged deliberately.

// Point is a constant representing a structure containing two u32s, "x" and "y".
// "x" has a default value, which wasn't possible in C.
Point :: struct {
    x: u32 = 1; // default value
    y: u32;
}

// Procedures that operate on a struct are ordinary procedures.
set_point :: (point: *Point, x: u32, y: u32) {
    point.x = x;
    point.y = y;
}

// A struct can contain declarations, including constant procedures, but these
// are names in the struct's scope, not methods with an implicit self.
Thing :: struct {
    x: float;

    describe_type :: () {
        print("x has type %\n", type_of(x));
    }
}

main :: () {
    // Variable "p" is a new Point, with x = 1 (default value) and y = 2.
    p := Point.{y = 2};

    // Fields are accessed as usual with the dot notation: variable.field.
    print("p.x: %\n", p.x); // 1
    print("p.y: %\n", p.y); // 2

    // Struct literals can name fields, omit fields that should keep defaults,
    // or omit the type when the target type is already known.
    p = .{x = 10, y = 30};

    set_point(*p, 10, 30);
    print("p.x: %\n", p.x); // 10
    print("p.y: %\n", p.y); // 30

    Thing.describe_type();
}
```

Procedures that operate on a value pass that value explicitly. There is no
implicit `self` parameter in a call such as `set_point(*p, ...)`.

### Using declarations.

`using` imports members of a struct, enum, or named import into the current scope.
Inside a struct, it exposes nested fields without changing the underlying data
layout.

```jai
#import "Basic";

Vector3 :: struct {
    x, y, z: float;
}

Transform :: struct {
    using position: Vector3;
    scale := 1.0;
}

move :: (using t: *Transform, dx, dy, dz: float) {
    x += dx;
    y += dy;
    z += dz;
}

main :: () {
    t: Transform;

    t.x = 10;          // Same storage as t.position.x.
    t.position.y = 20;

    move(*t, 1, 2, 3);
    print("position: %, %, %\n", t.x, t.y, t.z);
}
```

The `using` parameter in `move` brings `t`'s members into the procedure body, but
the call still passes `*t` explicitly. This is name lookup convenience, not a
class system; conflicting imported names are compile-time errors unless managed
with forms such as `using,except(...)` or `using,only(...)`.

### Multiple return values.

```jai
#import "Basic";

// Procedures can return several values.
lookup_user :: (id: int) -> name: string, found: bool {
    if id == 1 return "Ada", true;
    return "", false;
}

name, found := lookup_user(1);
if found print("user: %\n", name);
```

Use multiple return values for short-lived results. If the grouped data needs to
be stored, passed around, or named as a domain concept, define a small struct.

### Enumerations.

```jai
Simple_Status :: enum { OK; NOT_OK; }

Cardinal_Direction :: enum {
    NORTH;
    SOUTH;
    EAST;
    WEST;
}

// Enum values can also have explicit integer representations.
Fruit :: enum u32 #specified {
    BANANA :: 1;
    APPLE  :: 2;
    KIWI   :: 4;
}

main :: () {
    direction: Cardinal_Direction = .NORTH;
    x := ifx direction == .NORTH then true else false;

    // The if-case form can be marked #complete to ask for enum coverage checking.
    if #complete direction == {
        case .NORTH; print("north\n");
        case .SOUTH; print("south\n");
        case .EAST;  print("east\n");
        case .WEST;  print("west\n");
        case;        print("corrupt enum value\n");
    }
}
```

An enum declaration creates a data scope for enum constants. It is not a class;
keep behavior in ordinary procedures unless there is a specific reason to put a
constant declaration inside the enum scope.

### Unions.

```jai
#import "Basic";

Value_Storage :: union {
    boolean: bool;
    integer: s16;
    real: float32;
}

main :: () {
    storage: Value_Storage;
    storage.integer = 42;

    print("storage.integer: %\n", storage.integer);
}
```

As in C, an untagged union overlays storage for its fields. It is up to your code
to know which field is currently meaningful. Untagged unions are expected to be
deprecated; prefer tagged unions, or overlay struct fields explicitly:

```jai
Value_Storage2 :: struct {
    integer: s32;
    #overlay (integer) real: float32; // `real` shares storage with `integer`.
}
```

### Tagged unions.

```jai
#import "Basic";

Load_Result_Tag :: enum u8 {
    DATA;
    ERROR;
}

Load_Result :: union tag: Load_Result_Tag {
    .DATA  ,, bytes: [] u8;
    .ERROR ,, message: string;
}

main :: () {
    result: Load_Result;
    result.tag = .ERROR;
    result.message = "file not found";

    // Struct literals can also assign to tagged unions.
    result = .{tag = .ERROR, message = "file not found"};

    if result.tag == {
        case .DATA;  print("bytes: %\n", result.bytes.count);
        case .ERROR; print("error: %\n", result.message);
    }

    print("result: %\n", result); // Prints {ERROR, file not found}.
}
```

Jai tagged unions expose the tag and fields directly. In this syntax, `,,`
associates a tag value with a field; code still switches on the tag explicitly
before reading the corresponding field.

### Defer.

```jai
#import "Basic";

main :: () {
    // Deferred statements run when their scope exits, in reverse order.
    defer print("leaving main\n");

    {
        defer print("leaving inner scope\n");
        print("inside inner scope\n");
    }

    print("back in main\n");
}
```

Use `defer` close to resource acquisition, such as after `alloc`, `New`, opening
a file, or pushing temporary state. For cleanup that depends on success or
failure, pair `defer` with explicit status/error handling.

### Implicit Context.

Every Jai procedure normally receives an implicit `context`. The standard context
contains conventions such as the current allocator, logger, assertion handler,
temporary storage, and stack trace. Each thread has its own context, and programs
can add their own fields with `#add_context`.

```jai
#import "Basic";

#add_context trace_id: int = 0;

do_work :: (label: string) {
    print("[%] trace %\n", label, context.trace_id);

    // `,,` temporarily changes Context only for this call.
    text := sprint("%: temporary text", label,, allocator = temp);
    print("%\n", text);
}

main :: () {
    new_context := context;
    new_context.trace_id = 100;

    push_context new_context {
        do_work("subtree"); // The whole subtree sees trace_id 100.
    }

    do_work("single call",, trace_id = 200); // Only this call sees 200.
    do_work("normal");                      // Back to the surrounding Context.
}
```

`push_context` is useful when an entire call subtree should use different
conventions. The `,,` call-site syntax is the lightweight form for changing one
or more context fields for a single call; an allocator value after `,,` is treated
as `allocator = value`.

### Memory allocators.
Memory is explicit in Jai. Common allocation helpers call `context.allocator`,
so callers can temporarily swap allocation policy without changing every API.
The standard library represents allocator state and behavior with `Allocator`.

```jai
#import "Basic";

show_resizable_array :: () {
    // A resizable array is contiguous and grows through its allocator.
    list: [..] u8;
    defer array_free(list); // Free using the allocator stored on the array.

    array_add(*list, 5);

    for item: list {
        print("item: %\n", item);
    }
}
```

### Allocation and cleanup.

```jai
#import "Basic";

allocate_two_buffers :: () -> bool {
    // alloc returns null if memory cannot be allocated.
    buf := cast(*u8) alloc(10);
    if !buf return false;

    // Defer memory release right after the allocation.
    defer free(buf);

    // Second allocation.
    // In case of failure, the first allocation is correctly released.
    buf2 := cast(*u8) alloc(10);
    if !buf2 return false;
    defer free(buf2);

    // ... use buf and buf2 here ...

    return true;
}
```

### Allocator patterns.

```jai
#import "Basic";

Thing :: struct { value: int; }

allocator_patterns :: () {
    // Allocate one typed value and free it later.
    thing := New(Thing);
    defer free(thing);

    // Resizable arrays store their allocator and use it when they grow.
    heap_array: [..] int;
    defer array_free(heap_array);
    for 1..3 array_add(*heap_array, it);

    // Temporary storage is exposed as the allocator `temp`.
    // It is useful for short-lived data that will be bulk-reset later.
    temp_array: [..] int;
    temp_array.allocator = temp;
    for 1..3 array_add(*temp_array, it);

    // The ,, call-site syntax temporarily changes context for one call.
    make_temp_string :: (name: string) -> string {
        return sprint("hello, %", name,, allocator = temp);
    }

    print("%\n", make_temp_string("Jai"));
}
```

Jai's allocator vocabulary is centered on the current `Context`, especially
`context.allocator`, plus ordinary allocator values such as `temp`. Data
structures that outlive the current call usually store the allocator they used.

### Compile-time execution.

```jai
#import "Basic";

// `$T` declares a compile-time type variable. Each concrete call bakes a
// procedure specialized for the solved type.
max :: (a: $T, b: T) -> T {
    return ifx a > b then a else b;
}

res1 := max(cast(u64) 1, 2);
res2 := max(10.50, 32.19);

factorial :: (x: int) -> int {
    if x <= 1 return 1;
    return x * factorial(x - 1);
}

// `#run` runs this procedure while compiling and stores the result as a constant.
FACTORIAL_5 :: #run factorial(5);

// Structs can take compile-time parameters too.
List :: struct (T: Type) {
    items: [..] T;
}

My_List :: List(u8);

main :: () {
    list: My_List;
    array_add(*list.items, 10);
}
```

Compile-time work is still Jai code: constants use `::`, polymorphic parameters
use `$`, and `#run` executes code during compilation. Related directives such as
`#if` let generated specializations keep only the branches they need.

### Auto-baked value parameters.

Putting `$` before a parameter's type solves a compile-time type variable, as in
`x: $T`. Putting `$` before the parameter name instead bakes the value itself
into the generated procedure. A `$count` argument must be known at compile time;
`$$count` accepts either a constant or a runtime value.

```jai
#import "Basic";

make_filled :: ($count: int, value: u8) -> [count] u8 {
    result: [count] u8;
    for * result it.* = value;
    return result;
}

describe_count :: ($$count: int) {
    #if is_constant(count) {
        print("constant count: %\n", count);
    } else {
        print("runtime count: %\n", count);
    }
}

main :: () {
    bytes := make_filled(4, 0xAA); // `bytes` has type [4] u8.
    print("bytes.count = %, first byte = %\n", bytes.count, bytes[0]);

    n := 3;
    describe_count(3); // Specialized for the constant value 3.
    describe_count(n); // Uses the non-constant version.
}
```

Because baked values are constants inside the procedure body, they can appear in
types and `#if` conditions. A `$$` parameter is useful when a fast constant path
and a general runtime path should share the same call syntax.

### Conditional compilation.

```jai
#import "Basic";

Available_OS :: enum { OPENBSD; LINUX; }
MY_OS :: Available_OS.OPENBSD;


// The following #if is based on a constant value.
// This means that the only possible outcome is known at compile-time.
// Thus, there is no need to build the rest of the possibilities.
// Similar to #ifdef in C, but checked by Jai's parser and compiler.
#if MY_OS == .OPENBSD {
    message :: "OpenBSD is awesome!";
} else #if MY_OS == .LINUX {
    message :: "Linux rocks!";
}
main :: () {
    print("%\n", message);
}

// The compiler also defines OS for target-specific code.
#if OS == .WINDOWS {
    platform_message :: "Windows";
} else #if OS == .LINUX || OS == .MACOS {
    platform_message :: "Unix-like";
} else {
    platform_message :: "other";
}
```

### Code insertion.

`#insert` parses and inserts code that is available at compile time. The inserted
code can come from a string, or from Jai syntax-tree data produced with `#code`
and compiler APIs.

```jai
#import "Basic";

make_times_two :: (name: string) -> string {
    builder: String_Builder;
    print_to_builder(*builder, "% *= 2;", name);
    return builder_to_string(*builder);
}

main :: () {
    score := 21;

    #insert #run make_times_two("score");

    print("score = %\n", score); // 42
}
```

Here `#run` executes `make_times_two` while compiling. The returned string is then
parsed, typechecked, and inserted into the current scope, so the generated code can
refer to `score` just like hand-written code at that location.

### Testing with assert.

```jai
#import "Basic";

is_even :: (x: int) -> bool {
    return (x & 1) == 0;
}

test_is_even :: () {
    assert(is_even(2));
    assert(!is_even(3));
}

main :: () {
    test_is_even();
}
```

Testing is ordinary Jai code: in assertion-enabled builds, use small procedures
plus `assert`, or a build/metaprogram workspace that compiles and runs larger
test code.

### Build workspaces.

Jai build logic is usually Jai code that runs at compile time. A build program can
create separate compiler workspaces, set their build options, and add source files
or generated source strings.

```jai
#import "Compiler";

build :: () {
    w := compiler_create_workspace("Game");
    if !w return;

    options := get_build_options(w);
    options.output_executable_name = "game_debug";
    set_build_options(options, w);

    add_build_file("src/main.jai", w);

    // This file is the build program; do not output an executable for it.
    set_build_options_dc(.{do_output=false});
}

#run build();
```

Workspaces are separate compilation environments: target code does not share the
build program's globals or imports. Larger build programs usually call
`add_build_file` for source files, `add_build_string` for generated source, and
may create several workspaces for debug, release, library, or tool builds.

### Directives and built-in queries.

Jai compiler directives usually start with `#`, while built-in queries such as
`type_of`, `size_of`, `type_info`, and `is_constant` are used like ordinary calls.
They work together for compile-time checks, conditional compilation, reflection,
and low-level code.

```jai
#import "Basic";

Value :: enum { ZERO; STUFF; BLAH; }

T :: type_of(3.0);
#assert(size_of(T) == 4);

main :: () {
    print("T is %, size %\n", T, size_of(T));

    value := cast(s64) Value.STUFF;
    print("enum as integer: %\n", value);

    #if is_constant(T) {
        print("T is known at compile time.\n");
    }
}
```

### Parameterized modules.

A module can declare import-time parameters in the first file loaded for that
module. Those parameters become constants inside the module, so they can control
`#if` blocks and other compile-time choices.

```jai
// In Rendering.jai, before other loaded files in the module:
#module_parameters(VERBOSE := false);

#import "Basic";

render :: () {
    print("rendering\n");

    #if VERBOSE {
        print("extra render diagnostics\n");
    }
}

// In the importing program:
Rendering       :: #import "Rendering";
Verbose_Render :: #import "Rendering"(VERBOSE=true);

main :: () {
    Rendering.render();
    Verbose_Render.render();
}
```

Imports with different parameter lists instantiate separate module instances,
with separate procedures, types, and global storage. Imports with identical
parameter lists are deduplicated; reordered names or explicitly passing a value
that matches a default still count as different parameter lists.

### Safety checks and guardrails.

- Module scopes and named imports reduce accidental name conflicts.
- Declarations are statically typed, and omitted values are default-initialized.
- Numeric casts are explicit and checked unless `cast,no_check` is requested.
- Arrays, array views, strings, and casts are bounds-checked in checking builds.
- Fixed arrays know `count` at compile time; array views and strings carry runtime counts.
- Pointers are explicit and nullable, with `*value` and `pointer.*` kept distinct.
- `#if`, `#assert`, `is_constant`, `type_of`, and `size_of` move many checks to compile time.
- Build logic and metaprograms are Jai code, so the compiler can typecheck them too.

## Further Reading

Start with the installed Jai examples in `~/jai-beta/jai/how_to/README.txt` and
read the numbered `how_to` files in order. The standard library source in
`~/jai-beta/jai/modules/` is also intended to be read directly.
