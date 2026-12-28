# T2 memory management

**Status:** DRAFT for perigrin's review (2026-12-28). Nothing here is built.

Points marked **[decided]** are perigrin's. Points marked **[proposal]** are
Claude's and are open to correction.

## Why

A program T2 compiles never frees memory. Compiled T2 therefore cannot compile
itself. Peak memory, one lowering run three ways, 2026-12-28:

| Input | Compiled T2, no frees | Compiled T2, Boehm for malloc | T2 run by perl |
|---|---|---|---|
| 1.6 KB | 225 MB | 31 MB | 38 MB |
| 56 KB | 728 MB | 55 MB | 43 MB |
| 201 KB | 4,569 MB | 166 MB | 69 MB |

T2's own wire is 19 MB. perl never collects cycles, so its column is what plain
reference counting achieves on this program.

## Decisions

- Compile-time ownership (Lobster) over precise counting (Perceus). **[decided]**
- Cycles leak for now; LXR's cycle tracing comes later. **[decided]**
- perl is the reference that behaviour is tested against. **[decided]**
- Boehm gets compiled T2 to self-compilation. It is a development aid and is
  not shipped. **[decided]**
- No runtime linking; static builds. **[decided, earlier]**

## Goal

A compiled program frees a value when perl would, wherever a program could tell
the difference, and no later than perl would everywhere else. The memory it
holds at any point is within a constant factor of perl's.

**Not goals:** collecting cycles, moving objects (Chalk keys tables by
`refaddr`), threads, borrow annotations, an ownership-checking mode.

## What perl does (5.44.0, each line run)

| Case | perl drops the value |
|---|---|
| `my $g` never used again | at the end of its scope, not at its last use |
| a temporary | at the end of the statement |
| variable or element overwritten, `undef`, `delete`, `shift` in void | at once, before the next statement |
| `my` in a loop body | at the end of each pass |
| items of a `foreach` over temporaries | after the loop |
| `die` out of an `eval` | before the code after the `eval` runs |
| captured by a closure | when the last closure goes |
| `local` | when the scope ends |
| a lexical file handle | closed at the end of its scope |
| a cycle | at program exit |

## The rules

### 1. A borrow conflict takes a count; it is not an error

Lobster reports an error where a borrowed value's owner is written while the
borrow is live. Chalk may refuse programs perl accepts, and does (a string
`eval` that is not constant). It need not here **[proposal]**: the pattern is
ordinary Perl, and one count makes it correct.

### 2. When a value is dropped

Plain Perceus drops at the last use. perl drops at the end of the scope. The two
differ only where the program can see it: a `DESTROY`, a weak reference, or a
file handle closing. So **[decided]**:

- **Observable** values follow perl's points in the table above. A value is
  observable if it may be, or may hold, an object whose class has a `DESTROY`, a
  file handle, or something weakly referenced. An unknown type is observable.
- **All others** drop at their last use.

If a program has no `DESTROY`, no weak references and no lexical file handle,
nothing in it is observable.

The loader refuses a `DESTROY` that does something, because nothing was ever
destroyed. That refusal goes once stage 4 passes.

### 3. Who owns

- An allocation is born with one owner: the variable, element, field, cell or
  statement temporary that first receives it.
- Another owner takes a count (`dup`). An owner ending gives one up (`drop`).
- A read is a borrow and costs nothing, while its owner provably outlives it.
- Where that cannot be proven, the borrow becomes an owner.

| Place | Rule |
|---|---|
| sub argument | borrowed: `@_` aliases the caller's variable, as in perl |
| `return` | hands over ownership |
| `push`, element store, field store, hash store | takes ownership |
| other runtime functions | borrow their arguments and return an owned value |
| closure cell | counted; the closure owns its cells |
| `foreach`, `map`, `grep` item | borrows the element; owns it if the body may change the list |
| merge (Phi) | owned if any arm is owned; a borrowing arm takes a count |
| `die` flag set after a call | the exit edge drops what the frame owns |

perl does not count what is on its argument stack. A sub that empties its
caller's array can leave `$_[0]` pointing at freed memory: on 5.44.0,
`our @a = ("hello"); sub f { @a = (); my @new = ("other") x 3; print $_[0] } f($a[0])`
prints "other". **[decided]** T2 keeps the argument alive until the call
returns, so it prints "hello". A `DESTROY` on such a value runs when the call
returns, later than perl's: the one place T2's drop points differ on purpose.

### 4. When the analysis is unsure

It counts. If it cannot count correctly either (a case not yet handled), the
value is **never freed, and is reported by name**. A leak is a missed
optimisation; a wrong free is a wrong answer. Where never freeing it would
itself be visible (a `DESTROY` that would not run), the program is refused by
name, as the loader does today.

## Design

### The count

One allocator, `t2_alloc(kind, size)`, replaces the 55 allocation calls in
`Runtime.pm`. It puts an 8-byte header before the block: the count and the kind.
Pointers and `refaddr` keep their present meaning.

| Kind | Owns |
|---|---|
| string bytes | nothing |
| boxed string | its bytes |
| array, hash, object | its elements, its index, its metaobject |
| cell (captured scalar) | its value |
| closure environment | its cells |
| reference to an element | the container |

Constants carry a count that never changes, so dropping one does nothing.
Dropping a long chain uses a worklist, not recursion, so it cannot overflow the
stack.

### Scope ends, in T1

T1 must say where a scope ends. Today it does not: B::SoN builds one graph for
`{ my $g = G->new; print "work" } print "after"` and for the same lines with no
inner block, and perl runs `DESTROY` at different points in the two.

B::SoN already has the mechanism, for `local` only: a stack of what each open
scope must undo, unwound on every way out (the block's end, `return`, `next`,
`last`, a `die` caught here, a `die` passing through). It becomes general
**[proposal]**: a scope's entry is any action, and leaving runs the entries in
reverse order, as perl's own save stack does.

| Entry | What leaving the scope puts in the graph |
|---|---|
| `local` of a name | the store that puts the old value back (as now) |
| `local` of an element | `ElemRestore` (as now) |
| a `my` that is observable (rule 2) | a new node, `ScopeDrop`: the variable's value is given up here |
| `defer`, `finally` | the block's own code (B::SoN refuses both today) |
| `foreach`'s variable | its old binding (a separate mechanism today) |

Each is an ordinary effect in the graph, so nothing downstream needs to know what
a scope is. There is no general "scope end" marker: it would hold back every
effect near it, and leave T2 to work out what the end means. `ScopeDrop` is the
one addition to the wire.

A `my` that is not observable gets no entry; T2 drops it at its last use.

### The pass

A new pass, `Chalk::Target::LLVM::Ownership`, runs after `Schedule`, which
already knows where each value is made and used. It adds `Dup` and `Drop` nodes;
`Printer` prints them. It turns each `ScopeDrop` into a drop at that point. Counts
are about how T2 stores values and when it schedules them, so they belong to T2.

Who owns and who borrows, and whether a sub keeps its argument, follow from the
graph alone. They are an analysis on T1, so another target can use them:
`Chalk::IR::Analysis::Ownership`. `Chalk::IR::Analysis` is only the parent class
that defines what an analysis is; the type inference it holds today moves to
`Chalk::IR::Analysis::Types`, until `Chalk::IR::Analysis::Flow` (type inference
by flow analysis, the project after this one) replaces it. **[decided]**

Which builtins keep an argument is a fact about perl. It goes in
`BuiltinTable`'s effect columns, not in T2.

Perceus requires exceptions to be ordinary control flow. T2's already are: `die`
sets a flag that is tested after the call. The one exception is `setjmp` in the
sort helper, whose scratch buffers are freed there today.

## Order of work

Each stage works on its own and is measured.

1. **Allocator and header.** Every block counted and tagged, nothing freed.
   Output unchanged.
2. **Strings and temporaries.** They hold no references, so they cannot form
   cycles or drop anything else.
3. **Arrays, hashes, objects, cells, closures.** Counts at every store and scope
   exit, no borrowing yet: correct first, slow. *Compiled T2 should now fit in
   memory without Boehm.*
4. **perl's drop points.** B::SoN's scope stack made general: first with `local`
   alone and the same wires as before, then `ScopeDrop`. `DESTROY`, file handles;
   the loader's refusal goes. `defer` and `finally` can follow at any time.
5. **Borrowing (Lobster).** Remove counts a live owner makes needless.
6. **Reuse (Perceus).** A block whose last count just went is handed to the next
   allocation of its size.

Later: LXR's cycle tracing; stack allocation of values that never escape.

## Testing

perl is the only reference for what a program does. Three checks on T2 itself:

- **Same output as perl**, for every existing test. New programs print from
  `DESTROY`, one for each line of the table above.
- **Poison mode.** Freed blocks are overwritten and never reused, and touching
  one stops the program by name. The whole T2 suite must pass in it.
- **Leak report at exit.** Blocks still counted, by kind. A program without
  cycles must report none.

Peak memory of the three programs measured above is recorded at each stage.

## Risks

- **A missed `dup` is a use after free**, and can be a silent wrong answer. This
  is the reason for stage order and for poison mode.
- **T2's own graph is cyclic** (a node lists its inputs and its consumers), so
  compiled T2 will leak each graph, as it does under perl. perl's peak shows
  that is affordable for one compilation, not for a server.
- **Larger graphs.** Where a scope has an entry, every call that may die needs a
  way out that runs it. Unknown types are observable, so at first many `my`
  variables would get one. The size of Chalk's own wire is measured before and
  after; better types shrink it.
- **Cost.** Stage 3 may be slower than today. Stage 5 is meant to win it back.
  Lobster reports removing about 95% of counts; that is for Lobster programs.

## Sources

- Lobster: `docs/papers/lobster-memory-management.md` (read in full), from <https://aardappel.github.io/lobster/memory_management.html>
- Perceus: `docs/papers/perceus-2020.pdf` (MSR-TR-2020-42 v4; searched for exceptions, cycles, sharing; not read in full)
- LXR: `docs/papers/zhao-2022-lxr.pdf` (not yet read; needed only for the later cycle stage)
- LLVM 18.1.3 `GarbageCollection.rst`: LLVM "does not itself provide a garbage collector"
