# LLVM Builder, Stages 0 and 1: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Lower straight-line programs of constants, arithmetic, comparisons and `print` with subs that return pieces of IR, and give perigrin the figures to judge the new shape by.

**Architecture:** Beside the old builder, which stays in use and is not changed. `Order` puts the nodes in a list, operands first; `Repr` gives each its LLVM type; one `Lowering` class per family turns a node and its lowered operands into a `Piece`; `Assembler` is the only object that changes state. Only the tests reach the new path.

**Tech Stack:** Perl 5.44.0 (`feature class`), B::SoN (perl5-son), LLVM 17 or later (`lli`).

**Spec:** `docs/specs/2026-12-31-llvm-builder-redesign.md`

Stages 2 to 5 get plans of their own, after perigrin has seen the figures of Task 7. They are information, not a pass mark (perigrin, 2026-12-31).

## Global Constraints

- `use 5.42.0; use utf8;`, two `# ABOUTME:` lines, `class` and signatures in every file; no `package` blocks, no `@_`, no subs called on a class name.
- `lib/` loads only Chalk's own modules and pragmas.
- Production lowering does not change: `Lower.pm`, `Builder.pm` and `Builder/*.pm` are not edited.
- T1 nodes are not mutated.
- What the new path cannot take dies with `T2: out of its slices (REASON)\n`.
- The same program gives byte-identical LLVM text in every run. The text may differ from the old builder's.
- Compiled programs give perl's stdout and exit status.
- Tests use `Test::Chalk`. Its `is` compares two arrays by address: compare lists with `is_deeply`.
- Test first, and a commit per task.

## Review Focus

1. A division by zero after a `print`: the earlier output appears, then perl's message on stderr and exit status 255 (Task 6).
2. Integers at the edges, `9223372036854775807 + 1` and constants past it: perl's digits, no wrap (Task 6).
3. NaN operands: `==` false, `!=` true, `<=>` undef (Task 6).
4. Numeric strings such as `"12abc"` and `"1e3"` as operands: perl's number (Task 6).
5. A program with one unsupported node among supported ones: refused by name, never partly lowered (Task 4).

## Environment

Outside the repository, once per machine. Perl must be built **with threads**: perl5-son does not compile against an unthreaded 5.44.0.

```bash
# in an empty directory, with perl-5.44.0.tar.gz from https://www.cpan.org/src/5.0/
./Configure -des -Dusethreads -Dprefix=$PFX -Dman1dir=none -Dman3dir=none && make -j4 && make install
# then, with $PFX/bin first on PATH, by cpanm --mirror https://www.cpan.org --mirror-only --notest:
#   Module::Build Sereal::Encoder Sereal::Decoder Test2::V0
# in a copy of perl5-son:
perl Makefile.PL && make -j4 && make install
export PERL5_SON_LIB=/path/to/perl5-son/lib
# for the count: a perl5-rhei checkout (branch version-5) at the commit the tool fits
git -C /path/to/perl5-rhei checkout 43e7536
```

Some T2 tests skip unless perl is at `~/.local/share/pvm/versions/5.44.0/bin/perl`: link `$PFX` there.

Check: `prove -j4 -Ilib t/bootstrap/ir/llvm-modulo-truncates-a-number.t t/bootstrap/ir/llvm-a-zero-divisor-dies.t` says `Result: PASS`, with nothing skipped. (Done on 2026-12-31 with Perl 5.44.0, perl5-son f060e5f4 and LLVM 18.1.3.)

## Files

| File | Holds |
|---|---|
| `lib/Chalk/Target/LLVM/Piece.pm` | What a lowering returns |
| `lib/Chalk/Target/LLVM/Order.pm` | A program's nodes in the order they are lowered |
| `lib/Chalk/Target/LLVM/Repr.pm` | The LLVM type of each |
| `lib/Chalk/Target/LLVM/Lowering/{Convert,Constants,Arithmetic,Comparisons,Print}.pm` | One family each |
| `lib/Chalk/Target/LLVM/Assembler.pm` | Blocks, string numbers, the finished module |
| `t/lib/Chalk/Test/NewPath.pm` | Runs a program through the new path |
| `t/bootstrap/ir/t2-new-*.t` | Their tests |

---

### Task 1: The baseline

The tool is in `tools/count/`: `count.pl` (from perl5-rhei), `groups.pl`, and `drive-old.pl`, a small program that lowers `print 9 / 2, 2 < 9` through today's builder.

**Files:**
- Create: `docs/plans/2026-12-31-llvm-builder-count-baseline.md`

**Interfaces:**
- Produces: `count.pl --own REGEX`: for the calls to subs whose full name matches, a row for all of them and one for each sub, with `calls`, `overlap`, `tested` and `either`; and why the reading ended, and when. Without `--own` the figure is over all the program loads, mostly `Node.pm`, and says little about the builder.
- Produces: `groups.pl FILE...`: the size of the largest group of subs that call each other, by a scan of the text.

- [ ] **Step 1:** Run both, with nothing else running:

```bash
perl tools/count/count.pl --rhei /path/to/perl5-rhei --out $NEW_DIR --lib lib \
    --own '^Chalk::Target::LLVM::(Builder|Lower)' ../tools/count/drive-old.pl
perl tools/count/groups.pl lib/Chalk/Target/LLVM/Builder.pm lib/Chalk/Target/LLVM/Builder/*.pm
```

  On 2026-12-31, at the code of 1195080c: Rhei stopped after 54 s in `Flow/Type.pm`, early in the lowering, having seen 207 calls of the builder's own subs: 41% overlap, 80% tested, 81% either, the same in two runs. The largest group was 143 of 356 subs.
- [ ] **Step 2:** Run the first again. Expected: it ends for the same reason, and the shares are within 3 points. A run that stops at a limit of time does not repeat exactly.
- [ ] **Step 3:** Write the baseline: both outputs, the Chalk and perl5-rhei commits, and that it is a partial count. Commit.

### Task 2: Piece

**Files:**
- Create: `lib/Chalk/Target/LLVM/Piece.pm`
- Test: `t/bootstrap/ir/t2-new-piece.t`

**Interfaces:**
- Produces: `Chalk::Target::LLVM::Piece->new(nodes => [LLVM nodes, in order], result => $node_or_undef, strings => [[$node, $text, $boxed], ...])`, with a reader for each; `nodes` and `strings` default to `[]`.
- Produces: `$piece->then($next) -> Piece`: a new one, both pieces' nodes and strings in order, `$next`'s result.

`strings` names nodes that print a string constant and need its number, which only the Assembler can give.

- [ ] **Step 1: Write the failing test**, with `Const` nodes `$a1`, `$a2` made by `Chalk::Target::LLVM::Node::_n`:

```perl
my $one = Chalk::Target::LLVM::Piece->new( nodes => [$a1], result => $a1 );
my $two = Chalk::Target::LLVM::Piece->new( nodes => [$a2], result => $a2, strings => [ [ $a2, 'x', false ] ] );
my $both = $one->then($two);
is_deeply [ map { refaddr $_ } $both->nodes->@* ], [ refaddr $a1, refaddr $a2 ], 'nodes in order';
is refaddr( $both->result ), refaddr($a2), "the second's result";
is scalar $both->strings->@*, 1, 'strings kept';
is scalar $one->nodes->@*, 1, 'the first is not changed';
```

- [ ] **Step 2:** `prove -Ilib t/bootstrap/ir/t2-new-piece.t`. Expected: FAIL, cannot locate `Piece.pm`.
- [ ] **Step 3:** Implement the class.
- [ ] **Step 4:** Run it again. Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 3: Lowering, one class per family

**Files:**
- Create: `lib/Chalk/Target/LLVM/Lowering/{Convert,Constants,Arithmetic,Comparisons,Print}.pm`
- Test: `t/bootstrap/ir/t2-new-lowering.t`

**Interfaces:**
- Consumes: `Piece` (Task 2).
- Produces: `Lowering::Convert->new->as($node, $type) -> Piece`: the rules of `as` in `Builder/Values.pm` for what is not an array. An unknown conversion dies `a conversion FROM -> TO`.
- Produces, on each other class: `ops() -> list of T1 operation names`, and `lower($t1_node, $type, @operands) -> Piece`, where `@operands` are the LLVM nodes already made.

| Class | `ops` | Rules, copied from `_value` in `Builder/Values.pm`; Print's from `walk` in `Builder/Control.pm` |
|---|---|---|
| Constants | Constant | of `const_type` `integer`, `number`, `string`, `boolean` (an `i1`: perl folds `1 == 1` to one) or `undef` only; an integer past IV_MAX is `ConstUV`; a UTF-8 string is `ConstUtf8` |
| Arithmetic | Add Subtract Multiply Divide Modulo Negate Coerce | each op's `i64`, `double` or `%Slot` form; `Divide` and `Modulo` give their message in `strings` |
| Comparisons | NumLt NumGt NumLe NumGe NumEq NumNe NumCmp StrEq StrNe StrLt StrGt StrLe StrGe StrCmp Not | `Cmp` on two machine numbers, else `SlotNumCmp`; strings by `StrCmp` or `StrCmpS` |
| Print | Print | to STDOUT only, one `Print` per operand; its result is a `Const` 1, print's value |

Refused by name here: a constant of any other `const_type` (a regex, a reference, a glob, code), anything under `use integer`, a `Coerce` of a glob, a list or an aggregate, and a `Print` with a filehandle. They belong to later stages.

- [ ] **Step 1: Write the failing test.** T1 nodes come from `Chalk::IR::NodeFactory`; operands are `Const` nodes.

```perl
is_deeply [ map { $_->op } $arith->lower( $add, 'i64', $i7, $i2 )->nodes->@* ], ['Arith'], 'two i64s: one add';
is_deeply [ map { $_->op } $arith->lower( $add, '%Slot', $i7, $i2 )->nodes->@* ], [ 'Convert', 'Convert', 'SlotArith' ], 'boxed, then added';
my $div = $arith->lower( $divide, 'double', $i7, $i2 );
like $div->strings->[0][1], qr/\AIllegal division by zero at /, 'its message is asked for';
is $cmp->lower( $num_lt, 'i1', $i7, $i2 )->result->type, 'i1', 'a comparison is an i1';
like dies { $arith->lower( $add_under_use_integer, 'i64', $i7, $i2 ) }, qr/T2: out of its slices \(.*use integer/, 'refused by name';
like dies { $consts->lower( $regex_constant, '%Slot' ) }, qr/T2: out of its slices \(.*regex/, 'a regex constant too';
```

  Also in this file, over the text of each `Lowering/*.pm`: none but `Convert` is named in another, and none names `Assembler`, `Order` or `Repr`. This keeps the families from calling each other in a circle.

- [ ] **Step 2:** Run it. Expected: FAIL, cannot locate the classes.
- [ ] **Step 3:** Implement the five classes.
- [ ] **Step 4:** Run it. Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 4: Order

**Files:**
- Create: `lib/Chalk/Target/LLVM/Order.pm`, `t/lib/Chalk/Test/NewPath.pm`
- Test: `t/bootstrap/ir/t2-new-order.t`

**Interfaces:**
- Produces: `Chalk::Target::LLVM::Order->new(ret => $return_node, ops => \%supported)`, with `ret` a reader, `nodes() -> list of T1 nodes` and `operands($t1_node) -> list of T1 nodes`. `nodes` leaves out `Start`, `Return` and `MemStart`: nothing lowers them. `operands` looks through numeric `Coerce`s under a numeric op, as `num_operands` does in `Builder/Shape.pm`.
- Produces: `Chalk::Test::NewPath->new->graph($perl_source) -> ($return_node, $mop)`, through B::SoN and `Chalk::CodeGen::Pipeline`. As `through_llvm` in `llvm-modulo-truncates-a-number.t`, but its `$select` keeps the graph and returns `()`. Otherwise the old builder lowers the graph first and leaves its types on the nodes, and a `Repr` that only read them would pass every test.

Rule: walk the control chain from `Start` to the `Return`. Just before each pinned node come its operands not yet listed, operands first. So a division that dies stands after every earlier `print`. Use a work list, not recursion.

Refused: any node reached whose operation is not in `ops` (or `Start`, `Return`, `MemStart`), and any program with `@Chalk::IR::Loader::PHASE_GRAPHS`.

- [ ] **Step 1: Write the failing test**

```perl
my @at = $order->nodes;    # of: my $x = 7; my $y = 2; print $x + $y; print $x / $y;
# for each node: every one of $order->operands($node) comes before it
# each node is listed once
# the Divide comes after the first Print
like dies { order_of('my $x = 7; print $x + 1; my @a = (1); print $a[0];') }, qr/T2: out of its slices \(/, 'one unsupported node refuses the program';
like dies { order_of('BEGIN { print 1 } print 2;') }, qr/T2: out of its slices \(/, 'a phase block refuses it';
```

- [ ] **Step 2:** Run it. Expected: FAIL, cannot locate `Order.pm`.
- [ ] **Step 3:** Implement both classes.
- [ ] **Step 4:** Run it. Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 5: Repr

**Files:**
- Create: `lib/Chalk/Target/LLVM/Repr.pm`
- Test: `t/bootstrap/ir/t2-new-repr.t`

**Interfaces:**
- Consumes: `Order` (Task 4).
- Produces: `Chalk::Target::LLVM::Repr->new(order => $order)`, `type($t1_node) -> 'i64' | 'double' | 'i1' | '%Str' | '%Slot'`. Worked out once at construction, in `Order`'s order, so no type is asked for before its operands' are known. The integer intervals it reads are already on the graph: the loader puts them there.

The rules are those of `_type_rule` and `arith_type` in `Builder/Shape.pm`, for the operations of Task 3.

- [ ] **Step 1: Write the failing test.** Make the `Repr` of each program first, and check that no node has a `shape('type')` yet. Then lower the program with today's builder, which leaves its answer there. For every node of `Order->nodes` that has one: `is $repr->type($node), $node->shape('type')`. Fail if fewer than 20 nodes were compared over the three programs. Programs:

```perl
q{my $x = 7; my $y = 2; print $x + $y, $x - $y, $x * $y, $x / $y, $x % $y, -$x;},
q{my $s = "12"; print $s * 2.5 - 1, $s == 12, $s eq "12", $s lt "2";},
q{my $x = 9223372036854775807; print $x + 1, $x <=> 1, !$x;},
```

- [ ] **Step 2:** Run it. Expected: FAIL, cannot locate `Repr.pm`.
- [ ] **Step 3:** Implement the class.
- [ ] **Step 4:** Run it. Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 6: Assembler, and whole programs

**Files:**
- Create: `lib/Chalk/Target/LLVM/Assembler.pm`
- Modify: `lib/Chalk/Target/LLVM/Node.pm` (one method), `t/lib/Chalk/Test/NewPath.pm`
- Test: `t/bootstrap/ir/t2-new-programs.t`

**Interfaces:**
- Consumes: everything above.
- Produces: `Chalk::Target::LLVM::Assembler->new(ret => $return_node)->text -> LLVM module text`.
- Produces: `Chalk::Target::LLVM::Node`'s `set_string_id($n)`, which sets `attr->{id}`. Only the Assembler calls it.
- Produces: `NewPath->run($source) -> { out, err, exit }` and `NewPath->perl($source)`, the same from perl itself.

`text` takes `Order`'s nodes one by one, hands each its lowered operands, appends the piece to the one block, numbers its strings in order of first use, and drops the piece. `SaveArgs` comes first, the terminator `['ret']` last. It then runs `Chalk::Target::LLVM::Ownership->new(blocks => ..., borrows => 1)->place`, and gives `Printer::print_module` the hash it reads: `{ fn => { blocks }, strs, boxed }`. `borrows` may be 1 because no supported operation runs the program's own code. An operation that may die needs no block here: with no `eval` in the program, the runtime dies.

- [ ] **Step 1: Write the failing test.** For each program: `out` and `exit` from `run` equal perl's. Several statements per program keep the file quick.

```perl
q{my $x = 7; my $y = 2; print $x + $y, "\n", $x - $y, "\n", $x * $y, "\n", $x / $y, "\n", $x % $y, "\n", -$x % $y, "\n";},
q{my $x = 7; my $y = 2; print $x < $y, "|", $x >= $y, "|", $x == $y, "|", $x != $y, "|", $x <=> $y, "|", !$x, "\n";},
q{my $s = "abc"; my $t = "abd"; print $s lt $t, "|", $s eq $t, "|", $s cmp $t, "|", $s ge $t, "\n";},
q{my $x = 9223372036854775807; print $x + 1, "\n", $x - 1, "\n", $x == 9223372036854775806, "\n", 18446744073709551615 - 1, "\n";},
q{no warnings; my $n = "nan"; my $m = $n + 0; print $m == $m, "|", $m != $m, "|", $m <=> 1, "|\n";},   # |1||
q{my $r = print "x"; print $r, "\n"; print 1 == 1, "\n";},   # x1, then 1
q{no warnings; my $s = "12abc"; my $e = "1e3"; print $s + 1, "\n", $e * 2, "\n";},
q{my $z = 0; print "before\n"; print 1 / $z; print "after\n";},
q{my $z = 0; print "before\n"; print 1 % $z; print "after\n";},
```

  On 2026-12-31 each of these held only stage 1's operations and gave perl's output through today's builder.

  Also: `print qr/x/` and `my $r = \1; print $r > 5` are refused by name; `err` matches `qr/\AIllegal division by zero at .* line \d+\.\n/` for the division; and the text of the first program is byte-identical from two processes with `PERL_HASH_SEED=1` and `PERL_HASH_SEED=2`.

- [ ] **Step 2:** Run it. Expected: FAIL, cannot locate `Assembler.pm`.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run it. Expected: PASS, nothing skipped.
- [ ] **Step 5:** Run `prove -j4 -Ilib t/bootstrap/ir/t2-new-*.t t/bootstrap/style-every-module-is-a-class.t t/bootstrap/lib-loads-no-outside-modules.t`. Expected: PASS, except `lib-loads-no-outside-modules.t`, which already failed before this plan on the `use bytes` in `lib/Chalk/IR/Node/Constant.pm`; it must name nothing new.
- [ ] **Step 6:** Commit.

### Task 7: The figures, for perigrin to judge

**Files:**
- Create: `tools/count/drive-new.pl`, `docs/plans/2026-12-31-llvm-builder-stage-1-result.md`

**Interfaces:**
- Consumes: the tools and baseline (Task 1), the new files (Tasks 2 to 6).

- [ ] **Step 1:** Write `drive-new.pl`: the graph of `drive-old.pl`, through `Assembler`. No loader has seen that graph, so call `Chalk::IR::Analysis::Ranges::integer_intervals` on it first, as `Builder::build` does; without it the new path boxes what the old one keeps in machine numbers. Check that `lli` prints the same for both, and that in both texts `@program` calls `t2_div`, has an `icmp slt` and calls no `t2_slot_` function.
- [ ] **Step 2:** Count it as in Task 1, with `--own '^Chalk::Target::LLVM::(Piece|Lowering|Order|Repr|Assembler)'`, and run `groups.pl` on the new files.
- [ ] **Step 3:** Run every test: `prove -j4 -Ilib t/bootstrap/*.t t/bootstrap/ir/*.t`. Compare failures and skips with the same run on the commit before Task 2. Expected: no file fails or skips that passed before.
- [ ] **Step 4:** Write the result, old and new side by side: whether Rhei read the program to its end and in what time; `overlap` and `tested` for each sub; the largest group; what is still hard and why; and how the new code was to write and to read.
- [ ] **Step 5:** Commit, and give perigrin the result. **Stop here: perigrin judges the figures, and decides on stage 2.** No figure ends the redesign by itself.

What the result must say about its own figures:

- `overlap` is the one that bears on the design: the call writes to something two ways lead to.
- `tested` is not. It counts any sub that calls a method on a parameter: every `$b` sub of the old builder, and every `lower($t1_node, ...)` of the new one.
- Calls to field readers are never hard, and the new classes have many. Give the share with and without them.
- Say for each side how far Rhei read. The old one stops while types are settled, before `value`, so its shares say nothing of lowering. The two are also not the same work: the old builder handles calls, loops and containers. These are the builder's simplest operations, so good figures do not prove the design for the rest.
- The largest group is weak evidence too: stage 1 replaces only a small part of it.

## What the spec asks that waits

| In the design | Why not here |
|---|---|
| Program facts object | No operation of stage 1 asks one |
| How each node is wanted | Every use here takes a value |
| Several blocks, the queue of subs | Straight-line programs with no subs |
