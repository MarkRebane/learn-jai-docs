// Jai compile-time metaprogramming inside an ordinary program.
// Verify: jai metaprogramming.jai && ./metaprogramming   (prints "metaprogramming: OK")
// Core language: see language.jai. Build metaprograms and workspaces: see build.jai.

// ---------------------------------------------------------------- #run.

// #run executes any Jai code during compilation; the result becomes a constant.
factorial :: (x: int) -> int {
    if x <= 1 return 1;
    return x * factorial(x - 1);
}

FACTORIAL_5 :: #run factorial(5);
#assert(FACTORIAL_5 == 120);            // #assert checks a constant at compile time.

#run print("[compile time] this prints while compiling.\n");   // Statement #run.

// ---------------------------------------------------------------- Constants.

// #compile_time procedures can only run during compilation (and may cast Type to *Type_Info).
member_count :: (T: Type) -> int #compile_time {
    return (cast(*Type_Info_Struct) cast(*Type_Info) T).members.count;
}

demo_constants :: () {
    x := 1;
    #assert(is_constant(42) && is_constant(FACTORIAL_5));
    assert(!is_constant(x));            // is_constant itself always evaluates at compile time.

    #assert(member_count(Sparse(4, int)) == 2);

    // #caller_location captures the call site; useful for logging and asserts.
    line_of_caller :: (loc := #caller_location) -> int { return loc.line_number; }
    assert(line_of_caller() > 0);
}

// ---------------------------------------------------------------- #insert.

// #insert parses a compile-time string (or Code) as code, right here.
GENERATED :: #string END_CODE
answer :: () -> int { return 42; }
END_CODE
#insert GENERATED;                      // #string heredoc; delimiter is any identifier.

// Inside a struct body, #insert generates members.
Tuple :: struct (N: int) {
    #insert #run gen_members(N);        // Produces "e0: float; e1: float; ..." below.
}

gen_members :: (n: int) -> string {
    builder: String_Builder;
    for 0..n-1 print_to_builder(*builder, "e%: float;\n", it);
    return builder_to_string(*builder);
}

demo_insert :: () {
    assert(answer() == 42);

    y := #insert "6 * 7;";              // Expression form: one expression, trailing semicolon required.
    assert(y == 42);

    t: Tuple(3);
    t.e2 = 1.5;
    assert(t.e2 == 1.5);
}

// ---------------------------------------------------------------- Macros.

// #expand marks a macro: the body splices into the call site at compile time.
run_twice :: (code: Code) #expand {     // Code parameters carry unevaluated caller code.
    #insert code;
    #insert code;
}

// Bind the names to export into a fresh scope. The caller imports them with using.
Declare_Counter :: () -> Scope #expand {
    exports :: #scope_make(null);
    counter := 0;
    #scope_bind(exports)(counter);
    return,macro_constant exports;      // Keeps the result constant and must be the sole return.
}

// A Scope is a compile-time namespace. #scope_caller captures it as a default argument.
Defer_Increment :: (enabled: bool, caller := #scope_caller) #expand {
    if enabled {
        defer,scope(caller) caller.total += 1;  // Runs at caller scope exit if reached.
    }
}

Return_If_Zero :: (value: int) #expand {
    if value == 0 return,invoker 0;      // Returns from the procedure that invoked the macro.
}

// #insert -> string runs the block at compile time and inserts the returned string.
squared :: (x: int) -> int #expand {
    #insert -> string { return "y := x * x;"; }
    return y;
}

demo_macros :: () {
    total := 0;
    run_twice(#code { total += 5; });   // #code quotes code without running it.
    assert(total == 10);

    using Declare_Counter();
    counter += 1;
    assert(counter == 1);

    {
        Defer_Increment(true);
        Defer_Increment(false);
        assert(total == 10);
    }
    assert(total == 11);

    double_or_zero :: (value: int) -> int {
        Return_If_Zero(value);
        assert(value != 0);
        return value * 2;
    }
    assert(double_or_zero(0) == 0 && double_or_zero(3) == 6);

    assert(squared(6) == 36);
}

// ---------------------------------------------------------------- Code as data.

// compiler_get_nodes turns Code into a syntax tree; you can inspect it, rewrite it,
// and turn it back into Code with compiler_get_code.
surgery_sink: string;

uppercase_string_literals :: (c: Code) #expand {
    fix :: (code: Code) -> Code {
        root, expressions := compiler_get_nodes(code);
        for expressions {
            if it.kind != .LITERAL continue;
            literal := cast(*Code_Literal) it;
            if literal.value_type != .STRING continue;
            literal._string = to_upper_copy(literal._string);
        }
        return compiler_get_code(root);
    }
    modified :: #run fix(c);
    #insert,scope() modified;           // ,scope() lets re-made Code see the current scope.
}

// #caller_code (as a default argument) is the Code of the call that invoked the macro.
must_be_a_call :: (call := #caller_code) #expand {
    #run {
        nodes := compiler_get_nodes(call);
        assert(nodes.kind == .PROCEDURE_CALL);
        builder: String_Builder;
        print_expression(*builder, nodes);      // Turn a tree back into source text.
        assert(builder_to_string(*builder) == "must_be_a_call()");
    }
}

demo_code_as_data :: () {
    uppercase_string_literals(#code { surgery_sink = "quiet"; });
    assert(surgery_sink == "QUIET");    // The literal was rewritten at compile time.

    must_be_a_call();
}

// ---------------------------------------------------------------- for_expansion.

Sparse :: struct (N: s64, T: Type) {    // Occupied slots hold meaningful values.
    occupied: [N] bool;
    values:   [N] T;
}

sparse_set :: (s: *Sparse, index: int, value: s.T) {
    s.occupied[index] = true;
    s.values  [index] = value;
}

// A for_expansion makes for work on your type. The compiler supplies both scopes.
// Bind it and it_index for the caller to rename, then insert the body in body_scope.
for_expansion :: (s: Sparse, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    #assert(flags == 0) "Sparse supports forward iteration by value only.";
    for ok, slot: s.occupied {
        if !ok continue;
        it       := s.values[slot];
        it_index := slot;
        #scope_bind(iterators)(it, it_index);
        #insert,scope(body_scope) body;
    }
}

// Extra iterators get names; invoke with for :name.
evens :: (s: Sparse, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    #assert(flags == 0) "evens supports forward iteration by value only.";
    for :for_expansion v, i: s {
        if v & 1 continue;
        it       := v;
        it_index := i;
        #scope_bind(iterators)(it, it_index);
        #insert,scope(body_scope) body;
    }
}

demo_for_expansion :: () {
    s: Sparse(16, int);
    sparse_set(*s, 3, 30);
    sparse_set(*s, 9, 91);

    sum := 0;
    for s sum += it + it_index;         // Uses for_expansion.
    assert(sum == 133);

    even_sum := 0;
    for :evens v, i: s even_sum += v + i;
    assert(even_sum == 33);
}

// ---------------------------------------------------------------- #no_reset.

// Globals mutated during compilation reset to their declared values for runtime.
// #no_reset bakes the compile-time contents into the executable instead.
#no_reset baked_table: [4] u8;
plain_global: int;

#run {
    for * baked_table  it.* = cast(u8) (it_index + 1);
    plain_global = 99;
}

demo_no_reset :: () {
    assert(baked_table[3] == 4);        // Survived from compile time.
    assert(plain_global == 0);          // Reset; the #run's write is gone.
    // Pointers do not survive the transition: compile-time addresses are meaningless at runtime.
}

// ---------------------------------------------------------------- main.

main :: () {
    demo_constants();
    demo_insert();
    demo_macros();
    demo_code_as_data();
    demo_for_expansion();
    demo_no_reset();
    print("metaprogramming: OK\n");
}

#import "Basic";
#import "Compiler";                     // compiler_get_nodes, Code_* node types.
#import "Program_Print";                // print_expression: syntax tree back to text.
#import "String";                       // to_upper_copy.
