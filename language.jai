// Jai core language in one integrated program.
// Verify: jai language.jai && ./language   (prints "language: OK")
// File-scope declarations are order-independent; each name is declared once and reused.
// Build system: see build.jai. Compile-time metaprogramming: see metaprogramming.jai.

// ---------------------------------------------------------------- Values.

MAX_ENTITIES :: 8;             // `::` declares a constant.

demo_values :: () {
    count: int = 1;            // name: type = value. `int` is s64. Also: u8..u64, s8..s64.
    count = 2;
    inferred := 3;             // Type inferred.
    zeroed: float;             // Omitted values are zero-initialized. `float` is float32.
    ratio: float64 = 0.5;

    billion    := 1_000_000_000;
    mask       := 0b1010;
    address    := 0xFF80_0000;
    ieee_one: float = 0h3F80_0000;      // IEEE bit pattern.
    assert(ieee_one == 1.0);

    // Literal defaults: s64, float32, string, bool.
    #assert(type_of(1) == s64 && type_of(3.0) == float32);

    // Widening is implicit when the destination covers the source range.
    // Debug builds check narrowing integer casts. Our release build disables that check.
    big: u16 = 300;
    wide: u32 = big;
    small := cast,no_check(u8) big;     // Keep the low 8 bits.
    auto_cast_works: u64 = xx count;    // xx casts to whatever the context wants.
    assert(wide == 300 && small == 44 && auto_cast_works == 2 && size_of(u16) == 2);
    #if false { trap := cast(u8) big; } // Fails with cast bounds checks enabled.

    shifted := 1 << 4;                  // Bit shifts.
    assert(shifted >> 2 == 4);
    scratch: [8] u8 = ---;              // = --- deliberately skips zero-initialization.
}

// ---------------------------------------------------------------- Branching.

demo_branching :: () {
    a, b := true, false;
    assert(a || b && !b);

    if a then assert(a);        // if cond statement; `then` and braces optional.
    if a { } else if b { } else { }

    pick := ifx a then 1 else 2;        // Expression-if (ternary).
    assert(pick == 1);

    // Pointers, integers, and strings are truthy: non-null / non-zero / non-empty.
    p: *int;
    empty := "";
    if p || empty assert(false);
}

// ---------------------------------------------------------------- Enums.

Entity_Kind :: enum u8 #specified {     // #specified: values are explicit and stable.
    NONE   :: 0;
    PLAYER :: 1;
    ROCK   :: 2;
}

Ability :: enum_flags {                 // Bit flags; members are powers of two.
    FLIES;
    SWIMS;
    BURROWS;
}

demo_enums :: () {
    kind := Entity_Kind.ROCK;
    kind = .PLAYER;                     // Unary dot: enum type inferred from context.
    assert(kind == .PLAYER && cast(u8) kind == 1);

    abilities: Ability = .FLIES | .SWIMS;
    abilities &= ~.SWIMS;
    assert(abilities & .FLIES && !(abilities & .SWIMS));

    assert(enum_names(Entity_Kind).count == 3);        // Reads the enum's type info.
    assert(enum_values_as_s64(Entity_Kind)[2] == 2);
}

// ---------------------------------------------------------------- Structs.

Vector2 :: struct {
    x, y: float;
    #overlay (x) elements: [2] float;   // elements shares storage with x, y.
}

Entity_Id :: #type,distinct u32;        // Same representation as u32; non-literals need a cast.
Path      :: #type,isa string;          // One-way variant: a Path passes where a string is expected.

Entity :: struct {
    id:        Entity_Id;
    kind:      Entity_Kind;
    name:      string;
    position:  Vector2;
    abilities: Ability;
    health:    int = 100;               // Default value.

    SPAWN_HEALTH :: 100;                // Structs may contain constants; no methods, no implicit self.
}

Player :: struct {
    #as using base: Entity;             // Subtype: a *Player converts implicitly to *Entity.
    score: int;
}

// @Note after a declaration tags it for metaprograms; inert at runtime. See build.jai.
describe :: (e: Entity) -> string {
    return tprint("% hp=%", e.name, e.health);
} @Inspect

// Calling a #deprecated procedure reports a compile-time warning.
legacy_describe :: (e: Entity) -> string #deprecated "Use describe." {
    return describe(e);
}

demo_structs :: () {
    e := Entity.{name = "Ada", kind = .PLAYER};   // Literal; unnamed fields keep defaults.
    assert(e.health == 100 && e.id == 0);
    e.position = {3, 4};                         // Type inferred; fields positional or named.
    assert(e.position.elements[1] == 4.0);
    assert(Entity.SPAWN_HEALTH == 100);

    p: Player;
    p.name = "Bob";                     // base's members reachable through `using`.
    hurt :: (target: *Entity) { target.health -= 10; }
    hurt(*p);                           // #as converts *Player to *Entity.
    assert(p.health == 90);

    id: Entity_Id = 7;                  // Literals initialize distinct types...
    n: u32 = 7;
    id = cast(Entity_Id) n;             // ...non-literals must cast.

    open :: (path: string) -> string { return path; }
    config: Path = "game.cfg";
    assert(open(config) == "game.cfg"); // isa-variant downcasts implicitly.

    assert(describe(e) == "Ada hp=100");
}

// ---------------------------------------------------------------- Unions.

Shape_Kind :: enum u8 { CIRCLE; BOX; }

Shape :: union tag: Shape_Kind {        // Tagged union: fields overlay; tag says which is live.
    .CIRCLE ,, radius:  float;
    .BOX    ,, extents: Vector2;
}
// Untagged `union { ... }` exists; deprecation is anticipated. Prefer tagged unions or #overlay.

demo_unions :: () {
    s := Shape.{tag = .CIRCLE, radius = 2.0};
    if s.tag == {
        case .CIRCLE; assert(s.radius == 2.0);
        case .BOX;    assert(false);
    }
}

// ---------------------------------------------------------------- Arrays.

demo_arrays :: () {
    fixed: [MAX_ENTITIES] int;          // Inline storage; count known at compile time.
    assert(fixed.count == 8 && fixed[0] == 0);

    primes := int.[2, 3, 5, 7];         // Array literal; type [4] int.
    view: [] int = primes;              // View = count + data pointer.
    view.count = 2;
    assert(view[1] == 3);

    grid: [2][2] float = [[1, 0], [0, 1]];  // The destination gives the element type.
    assert(grid[1][1] == 1.0);

    none: [] int = [];                  // Empty literal: count 0, data guaranteed null.
    assert(none.count == 0 && none.data == null);

    // A fixed array with a constant index is checked at compile time.
    // Our debug build also checks array bounds at runtime.
    #if false { trap := primes[99]; }
}

// ---------------------------------------------------------------- Strings.

demo_strings :: () {
    greeting := "hello";                // string = byte count + data. Literals have a trailing zero.
    assert(greeting.count == 5 && greeting[0] == #char "h");

    slice := greeting;                  // Slice by adjusting the view; no copy.
    slice.data  += 1;
    slice.count  = 3;
    assert(slice == "ell");
    assert(slice.data + slice.count == *greeting[4]);  // The view ends just before 'o'.
    // Strings are byte arrays; UTF-8 codepoints span multiple bytes.
}

// ---------------------------------------------------------------- Procedures.

// name :: (args) -> return { body }. Defaults, named arguments, multiple returns.
make_entity :: (kind: Entity_Kind, name: string, x := 0.0, y := 0.0) -> Entity {
    e := Entity.{kind = kind, name = name, position = {x, y}};
    return e;
}

// Return the status first so a caller taking one result gets the flag.
find :: (entities: [] Entity, name: string) -> bool, *Entity {
    for * entities  if it.name == name  return true, it;
    return false, null;
}

total_health :: (entities: .. Entity) -> int {  // Varargs arrive as a view.
    sum := 0;
    for entities sum += it.health;
    return sum;
}

// Return values can be named and defaulted; `return` alone or by name uses the defaults.
divide :: (a: int, b: int) -> ok := false, quotient: int = 0 {
    if b == 0 return;
    return true, a / b;                 // Also valid: return quotient = a / b, ok = true;
}

fast_double :: inline (x: int) -> int { return x + x; }   // Inlined at every call site.

demo_procedures :: () {
    ada  := make_entity(.PLAYER, "Ada", y = 2.0);       // Named argument skips x.
    rock := make_entity(.ROCK, "Boulder");

    pair := Entity.[ada, rock];
    found, hit := find(pair, "Ada");
    assert(found && hit.position.y == 2.0);
    assert(!find(pair, "Bob"));

    assert(total_health(ada, rock) == 200);
    assert(total_health(..pair) == 200);                // Spread an array into varargs.
    // Jai may copy large arguments or pass them by reference. Use a pointer to mutate.

    ok, q := divide(9, 3);
    assert(ok && q == 3);
    ok, q = divide(1, 0);
    assert(q == 0 && !ok);                              // The defaults came back.

    d := inline fast_double(2);                         // inline/no_inline also work per call site.
    assert(d == 4);
}

// ---------------------------------------------------------------- Operators.

operator +  :: (a: Vector2, b: Vector2) -> Vector2 { return {a.x + b.x, a.y + b.y}; }
operator *  :: (v: Vector2, s: float)   -> Vector2 #symmetric { return {v.x * s, v.y * s}; }
operator == :: (a: Vector2, b: Vector2) -> bool { return a.x == b.x && a.y == b.y; }
// #symmetric also accepts the arguments flipped; != derives from == automatically.

Pool :: struct (T: Type, N: s64) {      // Polymorphic struct: compile-time parameters.
    items: [N] T;
    count: int;
}

pool_add :: (pool: *Pool($T, $N), item: T) -> *T {
    pool.items[pool.count] = item;
    pool.count += 1;
    return *pool.items[pool.count - 1];
}

operator []  :: (pool: Pool($T, $N), index: int) -> T   { return pool.items[index]; }
operator []= :: (pool: *Pool($T, $N), index: int, value: T) { pool.items[index] = value; }
// *[] returns a slot's address. Defining only *[] covers reads and writes; when [] / []=
// also exist they win for `a[x]` / `a[x] = v`, and *[] serves `*a[x]`.
operator *[] :: (pool: *Pool($T, $N), index: int) -> *T { return *pool.items[index]; }

demo_operators :: () {
    v := Vector2.{1, 2} + Vector2.{3, 4};
    v  = 2.0 * v;                           // Argument order flipped; allowed by #symmetric.
    assert(v == Vector2.{8, 12} && v != Vector2.{0, 0});

    pool: Pool(Entity, MAX_ENTITIES);
    pool_add(*pool, make_entity(.ROCK, "R1"));
    pool[0] = make_entity(.ROCK, "R2");     // Uses operator []=.
    assert(pool[0].name == "R2");           // Uses operator [].
    slot := *pool[0];                       // Uses operator *[].
    slot.health -= 1;
    assert(pool[0].health == 99);
}

// ---------------------------------------------------------------- Control flow.

demo_control_flow :: () {
    i, evens := 0, 0;
    while i < 10 {
        defer i += 1;                   // defer runs at scope exit, even on continue.
        if i & 1 continue;
        evens += 1;
    }
    assert(evens == 5);

    sum := 0;
    for n: 1..4 sum += n;               // Ranges are inclusive.
    assert(sum == 10);

    values := int.[10, 20, 30];
    for values          sum += it;      // Default names: it, it_index.
    for v, j: values    sum += v * j;   // Named value and index.
    for * values        it.* += 1;      // Iterate by pointer to mutate.
    for < v: values     { assert(v == 31); break; }   // for < iterates backward.

    for outer: values {                 // Named iterators target break/continue.
        for inner: values {
            if inner == 21 continue outer;
            if outer + inner > 60 break outer;
        }
    }

    while attempts := i < 13 {          // Naming the condition names the loop.
        defer i += 1;
        if i == 11 break attempts;
    }

    kind := Entity_Kind.PLAYER;
    if kind == {                        // Switch on constants.
        case .PLAYER; #through;         // Explicit fallthrough.
        case .ROCK;   assert(true);
        case;         assert(false);    // Default case.
    }
    if #complete kind == {              // #complete: compile error if a member is missing.
        case .NONE;
        case .PLAYER;
        case .ROCK;
    }
}

// ---------------------------------------------------------------- using.

move :: (using e: *Entity, delta: Vector2) {    // using imports members into scope.
    position += delta;                          // position, not e.position.
}

demo_using :: () {
    e := make_entity(.PLAYER, "Ada");
    move(*e, {1, 1});
    assert(e.position.x == 1.0);

    using Entity_Kind;                  // Works on enums and named imports too.
    assert(e.kind == PLAYER);

    // using,only / using,except manage name conflicts; using,map rewrites names at compile time.
    shout :: (names: [] string) { for * names it.* = tprint("loud_%", it.*); }
    Wrapped :: struct {
        using,only(x) offset: Vector2;          // Only x leaks into Wrapped's scope.
        using,map(shout) tag: struct { quiet: u8; };
    }

    w: Wrapped;
    w.x = 5;                            // Same storage as w.offset.x.
    w.loud_quiet = 1;                   // Renamed by shout at compile time.
    assert(w.offset.x == 5.0 && w.tag.quiet == 1);
}

// ---------------------------------------------------------------- Memory.

// This fixed arena serves allocations that need at most 8-byte alignment.
Arena :: struct {
    buffer: [4096] u8;
    used:   s64;
}

arena_allocator_proc :: (mode: Allocator_Mode, size: s64, old_size: s64,
                         old_memory: *void, allocator_data: *void) -> *void {
    arena := cast(*Arena) allocator_data;
    if size < 0 return null;
    if #complete mode == {
        case .RESIZE;
            if size <= old_size return old_memory;
            #through;
        case .ALLOCATE;
            if size > arena.buffer.count - arena.used return null;
            result := arena.buffer.data + arena.used;
            arena.used += (size + 7) & ~7;         // Keep the next slot 8-byte aligned.
            if mode == .RESIZE && old_memory memcpy(result, old_memory, old_size);
            return result;
        case .FREE;     // The arena frees everything at once; individual frees are no-ops.
        case .STARTUP; case .SHUTDOWN; case .THREAD_START; case .THREAD_STOP;
        case .CREATE_HEAP; case .DESTROY_HEAP; case .IS_THIS_YOURS; case .CAPS;
    }
    return null;
}

demo_memory :: () {
    // Heap: New allocates one typed value with context.allocator.
    e := New(Entity);
    defer free(e);
    assert(e.health == 100);            // New applies default values.

    raw := alloc(16);                   // Untyped bytes.
    defer free(raw);

    // Resizable array: contiguous, grows through the allocator it remembers.
    list: [..] int;
    defer array_free(list);
    for 1..3 array_add(*list, it);
    assert(list.count == 3);

    for list if it == 2 remove it;      // remove swaps in the last element; order changes.
    assert(list.count == 2);

    // Swap allocation policy for a scope.
    arena: Arena;
    {
        push_allocator(arena_allocator_proc, *arena);
        byte := New(u8);
        byte.* = 42;
        grown := cast(*u8) realloc(byte, 9, 1);
        assert(grown && grown.* == 42 && cast(u64) grown % 8 == 0);
        assert(realloc(grown, 1, 9) == grown);
        used := arena.used;
        assert(!alloc(arena.buffer.count) && arena.used == used);
        arena_entity := New(Entity);
        assert(arena_entity.health == 100 && arena.used >= used + size_of(Entity));
    }

    // Temporary storage: linear allocator reset in bulk; `temp` is its Allocator value.
    scratch := tprint("% temp", 1);
    named   := sprint("% pts", 2,, allocator = temp);   // ,, overrides context for one call.
    assert(scratch == "1 temp" && named == "2 pts");
    reset_temporary_storage();
}

// ---------------------------------------------------------------- Context.

// Ordinary Jai calls pass the thread's context implicitly. See #c_call below.
#add_context demo_tag: int;

log_count: int;
counting_logger :: (message: string, data: *void, info: Log_Info) { log_count += 1; }

tagged :: (base: int) -> int { return base + context.demo_tag; }

demo_context :: () {
    c := context;
    c.demo_tag = 7;
    push_context c {                    // The whole call subtree sees the new context.
        assert(tagged(0) == 7);
    }
    assert(tagged(0) == 0);
    assert(tagged(1,, demo_tag = 9) == 10);     // ,, overrides one field for one call.

    old := context.logger;
    context.logger = counting_logger;
    log("entity % spawned", "Ada");     // log() routes through context.logger.
    context.logger = old;
    assert(log_count == 1);

    depth := 0;                         // context.stack_trace: linked call records (debug builds).
    node := context.stack_trace;
    while node {
        depth += 1;
        node = node.next;
    }
    assert(depth >= 1);
}

// ---------------------------------------------------------------- String building.

demo_string_building :: () {
    builder: String_Builder;            // Efficient incremental construction.
    append(*builder, "entities:");
    print_to_builder(*builder, " %-%", 1, 2);
    assert(builder_to_string(*builder,, temp) == "entities: 1-2");

    // print/sprint/tprint format with %; %n selects an argument by position.
    assert(tprint("%2 then %1", "a", "b") == "b then a");
}

// ---------------------------------------------------------------- Polymorphism.

largest :: (a: $T, b: T) -> T {         // $T solved per call; each type bakes a specialization.
    return ifx a > b then a else b;
}

filled :: ($n: int, value: u8) -> [n] u8 {      // $name bakes the VALUE; usable in types.
    result: [n] u8;
    for * result it.* = value;
    return result;
}

made_constant :: ($$n: int) -> bool {   // $$: constant if the caller passes one, else runtime.
    #if is_constant(n) return true;
    else               return false;
}

revive :: (e: *$T/Entity) {             // Restriction: T must be Entity or an #as-subtype.
    e.health = 100;
}

scale_all :: (arr: [] $T, factor: T)
#modify { return T == int || T == float; }      // Runs at compile time; rejects other types.
{
    for * arr it.* *= factor;
}

adder :: (a: int, b: int) -> int { return a + b; }
add_forty_two :: #bake_arguments adder(b = 42); // New procedure with b fixed to a constant.

square     :: (x: $T) -> T { return x * x; }
square_int :: #bake_constants square(T = int);  // Bakes the type parameter instead.

apply :: (x: $X, f: (x: X) -> X) -> X {         // Procedures are values; parameters can take them.
    return f(x);
}

Named :: struct { name: string; }
label_of :: (x: $T/interface Named) -> string { // T: any struct with Named's members.
    return x.name;
}

demo_polymorphism :: () {
    assert(largest(3, 4) == 4 && largest(0.5, 0.25) == 0.5);

    bytes := filled(4, 0xAA);
    assert(type_of(bytes) == [4] u8);

    n := 3;
    assert(made_constant(3) && !made_constant(n));

    p: Player;
    p.health = 1;
    revive(*p);
    assert(p.health == 100);

    values := int.[1, 2, 3];
    scale_all(values, 10);
    assert(values[2] == 30);
    // scale_all(string.["a"], "b");    // Compile error, rejected by #modify.

    assert(add_forty_two(1) == 43);
    assert(square_int(3) == 9);

    assert(apply(10, x => x + 1) == 11);        // x => expr: quick anonymous procedure.
    assert(label_of(make_entity(.PLAYER, "Ada")) == "Ada");    // Entity satisfies the interface.

    // Anonymous procedures; #this names the enclosing procedure, enabling recursion.
    twice := (x: int) -> int { return x * 2; };
    fact  := (x: int) -> int { if x <= 1 return 1; return x * #this(x - 1); };
    assert(twice(4) == 8 && fact(5) == 120);
}

// ---------------------------------------------------------------- Reflection.

Opaque :: struct #type_info_none { secret: int; }   // Hides members from runtime reflection.

demo_reflection :: () {
    t: Type = Vector2;                  // Types are first-class values.
    assert(t == Vector2 && type_of(3) == int);
    assert(type_info(Opaque).members.count == 0);

    info := type_info(Entity);          // Runtime reflection: members, offsets, sizes.
    found := false;
    for info.members if it.name == "health" {
        found = true;
        assert(it.offset_in_bytes >= 0 && it.type.runtime_size == 8);
    }
    assert(found);

    a: Any = 42;                        // Any = type info pointer + value pointer.
    assert(a.type.type == .INTEGER);
    assert((cast(*int) a.value_pointer).* == 42);
}

// ---------------------------------------------------------------- Platform.

#if OS == .LINUX || OS == .MACOS {
    libc :: #library,system "libc";     // Foreign procedures link from external libraries.
    getpid :: () -> s32 #foreign libc;
}

c_callback :: (x: s32) -> s32 #c_call { // C ABI; no implicit context arrives.
    push_context {                      // Build a fresh context before calling normal Jai code.
        x += cast(s32) context.demo_tag;
    }
    return x + 1;
}

sum_asm :: (a: int, b: int) -> int {
    #if CPU == .X64 {                   // #if compiles exactly one branch; the other never exists.
        result := a;
        // LLVM assumes #asm can touch memory. Use #asm,no_barrier to omit the clobber.
        #asm,no_barrier {               // x86-64 inline assembly; registers auto-allocated.
            add result, b;
        }
        return result;
    } else {
        return a + b;
    }
}

demo_platform :: () {
    #if OS == .LINUX   { assert(true); }        // OS and CPU are compiler-set constants.
    else #if OS == .WINDOWS { assert(true); }
    assert(sum_asm(3, 4) == 7);

    label := #ifx OS == .WINDOWS then "windows" else "posix";   // Static expression-if.
    assert(label == "posix" || label == "windows");
    #if OS == .LINUX || OS == .MACOS assert(getpid() > 0);
    assert(c_callback(1) == 2);
}

// ---------------------------------------------------------------- Modules.

// #import forms: #import "Name" (dumps exports into scope), Named :: #import "Name",
// #import,file "one_file.jai", #import,dir "path/to/module".
// #load "file.jai" adds a separate file scope to the same program or module.
Math :: #import "Math";

// A module can even come from a string. Module parameters configure it per import;
// different parameter values instantiate separate module copies.
Tuning :: #import,string #string END_MODULE
#module_parameters(SCALE := 1);
scaled :: (x: int) -> int { return x * SCALE; }
END_MODULE(SCALE = 3);

demo_modules :: () {
    assert(Math.length(Math.Vector2.{3, 4}) == 5.0);    // Namespaced; our Vector2 unaffected.
    assert(Tuning.scaled(2) == 6);
    assert(file_private_checksum("ab") == 195);         // Declared below under #scope_file.
}

// ---------------------------------------------------------------- main.

main :: () {
    demo_values();
    demo_branching();
    demo_enums();
    demo_structs();
    demo_unions();
    demo_arrays();
    demo_strings();
    demo_procedures();
    demo_operators();
    demo_control_flow();
    demo_using();
    demo_memory();
    demo_context();
    demo_string_building();
    demo_polymorphism();
    demo_reflection();
    demo_platform();
    demo_modules();
    print("language: OK\n");
}

#import "Basic";                        // Print, allocation, assert; imported once for the file.

#scope_file                             // Declarations below are private to this file.
// (#scope_export returns to public; #scope_module scopes to the enclosing module.)

file_private_checksum :: (s: string) -> int {
    sum := 0;
    for s sum += it;
    return sum;
}
