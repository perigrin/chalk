# T2 Memory, Stage 1: A Header on Every Block

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every block a compiled program can point at carries a count and a kind, so stage 2 can start freeing. Nothing is freed yet.

**Architecture:** One runtime function, `t2_alloc(kind, size)`, puts an 8-byte header in front of each block. Constants get the same header, marked "never freed". A checking mode stops a program that makes a value pointing at anything without a header.

**Tech Stack:** LLVM 18 IR text inside `lib/Chalk/Target/LLVM/Runtime.pm`; Perl 5.42 classes; `lli-18`, `llc-18`.

**Spec:** `docs/specs/2026-12-28-t2-memory-management.md`

## What is there today

- `Runtime.pm` has 58 calls of `malloc`, `calloc` or `realloc` in 49 functions, and no other file has any. 3 are `t2_msort`'s scratch buffers, which it frees.
- Strings are made by `t2_str` and `t2_str_utf8`; a string is boxed by `t2_box_str`; a tagged value by `t2_slot`.
- 98 of the runtime's 151 byte constants reach `t2_str`. The Printer adds the program's own: `@s<N>`, and a box, `@s<N>.box`.

## Global Constraints

- **Nothing is freed**, and no program's output changes.
- The wire and T1 do not change.
- A block's address is still the address of its contents: `refaddr` and `HASH(0x…)` keep their meaning.
- No runtime linking. `Impl.ll` is rebuilt (`tools/build-impl-runtime.pl`) before each commit that touches the runtime or the builder.
- A test is seen failing before its change.
- In `Runtime.pm` the IR is inside single-quoted Perl strings: `'` in a comment is written `\'`.

## Decisions this plan makes

- **The header is one `i64`:** bits 0–31 the count, 32–39 the kind, 40–63 the mark `0x7432A1`. The mark lets the checking mode tell a header from stray bytes.
- **A count with its top bit set never changes.** Constants use `0x80000000`. Dropping must read the count before writing it: constants are in read-only memory.
- **Constants get a header through an alias:** `@lit_x` becomes an alias of field 1 of `{ i64, [N x i8] }`. No use of `@lit_x` changes. Tried on `lli`, `llc -O0`, `llc -O2` and `opt -O2`.
- **All 151 byte constants get it**, not only the 98: one rule, and no list to keep.
- **`t2_msort` keeps `malloc`.** Its buffers never leave it, and its code (compiled from C) relies on 16-byte alignment. Blocks from `t2_alloc` are 8-byte aligned.
- **An owner that a block is inside of is not solved here.** Where a value points into the middle of a block, the checking mode finds it; task 3 records it for stage 3.

## The kinds

| # | Kind | Made by |
|---|---|---|
| 1 | string bytes | every `%buf` that becomes a `%Str` |
| 2 | boxed string | `t2_box_str` |
| 3 | array, hash, object | `t2_new_array` |
| 4 | an array's elements | `t2_agrow` |
| 5 | a hash's index | `t2_hindex` |
| 6 | cell | `t2_cell_new`, `t2_objscalar_bind` |
| 7 | closure's cells | `t2_env_new` |
| 8 | closure | `t2_code_new` |
| 9 | element alias | `t2_elv` |
| 10 | saved `local` hash entry | `t2_hlocal` |
| 11 | metaobject | `t2_tie`, `t2_mop_hash` |
| 12 | file handle | `t2_fh_new` |
| 13 | file handle's buffer | `t2_fh_fill` |
| 14 | scratch | `t2_asplice`, `t2_glob`, `t2_qx`'s name and read buffer, `t2_localtime_tm` |

## Review Focus

- A string constant that grows by `.=`: the append must copy it, never `realloc` a constant. (Task 1)
- A `realloc` of a null pointer, an array's first growth: it must make a header. (Task 1)
- The empty string, and a string holding a NUL. (Task 2)
- A reference to a package variable, `\our $x`: a static cell, not a heap one. (Task 2)
- A reference to a literal, `\"abc"`, and to an element, `\$a[0]`, kept after the array changes. (Task 3)

---

### Task 1: One allocator

**Files:**
- Modify: `lib/Chalk/Target/LLVM/Runtime.pm`
- Test: `t/bootstrap/ir/t2-every-block-has-a-header.t`

**Interfaces:**
- Produces: `i8* @t2_alloc(i8 %kind, i64 %size)`; `i8* @t2_realloc(i8 %kind, i8* %p, i64 %size)`, where a null `%p` allocates and otherwise the count and kind stay. Both return the address after the header.

- [ ] **Step 1: Write the failing tests.** Read the runtime's text with `Chalk::Target::LLVM::Runtime->new->reached(...)`'s source, split at `define`:

```perl
is join( ' ', sort functions_calling(qr/\@(?:malloc|calloc|realloc)\(/) ),
    't2_alloc t2_msort t2_realloc', 'only the allocator and the sort ask for memory';
same( 'my $s = "ab"; $s .= "c" for 1 .. 3; print "$s ", "ab", "\n";', 'a constant appended to is not changed' );
same( 'my @a; push @a, $_ for 1 .. 40; print "@a\n";', 'an array grows from nothing' );
same( 'my %h; $h{$_} = $_ for 1 .. 40; print join( ",", map { $h{$_} } 1 .. 40 ), "\n";', 'a hash grows its index' );
```

`same` compares T2 with perl through `Chalk::CodeGen::Harness::TapDiff`, as `t2-a-loop-over-the-scalars-an-item-hands-on.t` does.

- [ ] **Step 2: Run it.** `prove -Ilib -It/lib t/bootstrap/ir/t2-every-block-has-a-header.t`
Expected: the first test fails, listing 49 functions; the other three pass.

- [ ] **Step 3: Add `t2_alloc` and `t2_realloc`, and replace every call** but `t2_msort`'s, with the kind from the table. `t2_glob`'s `calloc(1, 128)` becomes `t2_alloc(14, 128)` and a `memset`.

- [ ] **Step 4: Run it, `t2-emits-only-the-runtime-it-reaches.t` and `t2-runtime-strings-are-sized.t`.** Expected: PASS.

- [ ] **Step 5: Rebuild `Impl.ll`, run `impl-runtime-is-built-and-current.t`, commit.**

### Task 2: Constants and static cells

**Files:**
- Modify: `lib/Chalk/Target/LLVM/Runtime.pm` (its constants, `@t2_ro_pool`, the static `%Meta`s, `@t2_err.s`), `lib/Chalk/Target/LLVM/Printer.pm:33` (package scalars), `Printer.pm` `_strings`
- Test: `t/bootstrap/ir/t2-every-block-has-a-header.t`

**Interfaces:**
- Consumes: the header's layout from task 1.
- Produces: `Chalk::Target::LLVM::Runtime->header($kind)`, the `i64` of a constant's header, in decimal. The Printer uses it.

- [ ] **Step 1: Write the failing tests.** On the `.ll` of `our $x = "a\0b"; my $r = \$x; print length($r->$*), "", "z\n";`:

```perl
unlike $ll, qr/^\@[\w.]+ = private unnamed_addr constant \[\d+ x i8\]/m, 'no byte constant is bare';
unlike $ll, qr/^\@[\w.]+\.box = private constant %Str/m,                  'no box is bare';
unlike $ll, qr/^\@[\w.]+\.s = internal global %Scalar/m,                  'no package scalar is bare';
```

and `same(...)` on that program.

- [ ] **Step 2: Run it.** Expected: the three `unlike` tests fail; `same` passes.

- [ ] **Step 3: Give each a header.** The runtime's byte constants are rewritten once, where `@entities` is built, so their lines in `Runtime.pm` stay as they are. `@t2_ro_pool` becomes 256 of `{ i64, %Scalar }`; `t2_ro_pool`'s range check and its step change with it.

- [ ] **Step 4: Run it, and `t2-emits-only-the-runtime-it-reaches.t`** (an alias must bring its `.h` with it). Expected: PASS.

- [ ] **Step 5: Rebuild `Impl.ll`, commit.**

### Task 3: The checking mode

**Files:**
- Modify: `lib/Chalk/Target/LLVM/Runtime.pm`, and any place task 3 finds
- Modify: `docs/specs/2026-12-28-t2-memory-management.md` (what points inside a block)
- Test: `t/bootstrap/ir/t2-the-heap-check-finds-a-block-with-no-header.t`

**Interfaces:**
- Produces: `CHALK_T2_CHECK_HEAP=1` in the environment of the lowering. `t2_str`, `t2_str_utf8`, `t2_box_str` and `t2_slot` then check the pointer they are given.

The kind each tag must point at: 3 → boxed string; 5, 6, 7 → array; 8 → closure; 9 → cell; 10 → element alias; 11 → file handle. `t2_str`'s must be string bytes. On a mismatch: `T2: heap check: a value of tag T points at no block of its kind`, exit 255.

- [ ] **Step 1: Write the failing tests.** The first hands `t2_str` a bare `[3 x i8]` through a hand-written `main` appended to the runtime:

```perl
is run_checked($bare)->{exit}, 255, 'a string of bytes with no header stops';
like run_checked($bare)->{err}, qr/T2: heap check: /, '... by name';
is run_checked($good)->{out}, "hi\n", 'one with a header does not';
same_checked( 'my $r = \"abc"; my @a = (1, 2); my $e = \$a[0]; @a = (); print $r->$*, $e->$*, "\n";', 'references to a literal and an element' );
unlike lowered( $program, check => 0 ), qr/heap check/, 'off, the check is not in the program';
```

- [ ] **Step 2: Run it.** Expected: FAIL, the mode does not exist.

- [ ] **Step 3: Implement it** as other definitions of those four functions, chosen when the runtime's text is built. No other code builds a `%Str` or a `%Slot` from a pointer with `insertvalue` (checked).

- [ ] **Step 4: Run the whole T2 suite with it on:** `CHALK_T2_CHECK_HEAP=1 prove -j3 …`, the usual list, on a frozen copy. Expected: the same result as with it off.

- [ ] **Step 5: Settle each finding.** A block or constant with no header gets one, with a test. A value that points *inside* a block is allowed by the check, and is added to a table in the spec, "Values that point inside a block", with the function that makes it. Stage 3 needs that table.

- [ ] **Step 6: Commit.**

### Task 4: The heap report

**Files:**
- Modify: `lib/Chalk/Target/LLVM/Runtime.pm`, `lib/Chalk/Target/LLVM/Printer.pm`
- Test: `t/bootstrap/ir/t2-the-heap-report-counts-blocks-by-kind.t`

**Interfaces:**
- Consumes: the checking mode.
- Produces: in that mode, with `CHALK_T2_HEAP_REPORT=1` in the *program's* environment, one line a kind on STDERR at exit: `heap: KIND blocks N bytes M`. Later stages add `live`.

- [ ] **Step 1: Write the failing test.** A program that makes 10 more arrays than another reports at least 10 more of kind `array`; without the variable, STDERR is empty.

- [ ] **Step 2: Run it.** Expected: FAIL.

- [ ] **Step 3: Implement it:** two `[16 x i64]` counters in `t2_alloc`, printed where the program ends, `exit` and `die` included.

- [ ] **Step 4: Run it.** Expected: PASS. **Step 5: Commit.**

### Task 5: Measure, and prove nothing changed

- [ ] **Step 1: Full suites on frozen copies**, both repositories. Read the `Result:` line and every failure. Expected: only `test-chalk-gives-test-more-s-tap.t` 42–45 (known).
- [ ] **Step 2: Build compiled T2, lower the three measured programs.** Expected: each output identical to T2's under perl.
- [ ] **Step 3: Record in the spec's table**, beside today's numbers: peak memory, time, and blocks and bytes by kind. Expected: more memory than today, by about 8 to 16 bytes a block. Over 25% more on any program is a finding to report, not to accept.
- [ ] **Step 4: Commit, push to wip.** `pu` waits for perigrin.
