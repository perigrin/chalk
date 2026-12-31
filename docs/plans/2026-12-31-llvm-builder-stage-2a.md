# LLVM Builder, Stage 2, Part A: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Status: PROPOSED. perigrin has not approved it, and nothing is built.**

**Goal:** The new path takes programs with branches, strings and scalar variables, and is judged on the 25,900 audit probes instead of programs written for it.

**Architecture:** Still beside the old builder, which is not edited. `Order` gives a list of blocks instead of one list of nodes, each floating node standing where `Schedule.pm` puts it. `Choices.pm`, already a pass over T1, makes `?:`, `//`, `&&` and `||` into branches first, so no family makes a block. A new `Sequence` is how a family writes several nodes in a row.

**Tech Stack:** as for stages 0 and 1: Perl 5.44.0 with threads, perl5-son, `lli`.

**Spec:** `docs/specs/2026-12-31-llvm-builder-redesign.md`

## Why stage 2 is split

The four files of stage 2 (Values, Shape, Variables, Containers) are 4,449 lines: too much for one plan and one review. They also do not stand alone. Each row adds to those above it, and says how many programs then need nothing else, from every 26th audit probe (997; 876 give a graph) and all 526 programs of `t/corpus` (400 do):

| With | Probes | Corpus |
|---|---|---|
| Stage 1's operations | 1% | 4% |
| + scalar values | 2% | 4% |
| + choices as branches | 3% | 4% |
| + scalar variables | 4% | 4% |
| + containers | 9% | 20% |
| + calls of builtins | 20% | 28% |
| + loops | 31% | 36% |
| + subs and methods | 64% | 58% |

(By the names of operations only: an upper bound for each row.)

| Part | Takes | Shows |
|---|---|---|
| **A, this plan** | Blocks, choices, strings, scalar variables | Whether placing first works with more than one block |
| B | Containers and the builtins that work on them | The biggest gain of stage 2, about 4% to 20% |
| C, a proposal | Plain named subs and the queue of subs, **before** loops and regexes | Whether the queue ends the 143-sub group, the design's open question |

Part C changes the approved order, which puts calls at stage 4 because the bson session is editing `Calls.pm`. The new path is new files, so there is no conflict in the text, but a rule changed on `silent-nine` could be copied out of date. perigrin decides that after part B; nothing in part A depends on it.

Part A alone takes few programs: 46 of the 997 sampled, so about 1,200 of the 25,900. That is its weakness, and still far more than stage 1's eleven programs.

## Checked before writing this

- **`Schedule.pm` works without the old builder.** After `Choices.pm`, on the 46 sampled probes part A should take, it placed 470 of the 480 floating nodes that something uses. The other ten: eight variables (places to store into, not values), the assignment that binds one, and one constant.
- The old builder is judged `SAME` on all 46.

## Global Constraints

As in `docs/plans/2026-12-31-llvm-builder-stages-0-and-1.md`, with these changes:

- `Lower.pm`, `Builder.pm` and `Builder/*.pm` are not edited, nor are `Choices.pm` and `Schedule.pm`.
- **T1 is changed in one place only:** `Choices.pm` rewrites choices as branches in the graph, as it does today. No other class of the new path changes a T1 node. (The design says lowering does not mutate T1; removing this is for stage 5, when `Choices` stops leaning on `Builder`.)
- **B::SoN must take every new file.** Run `son-compare.t` before the last commit of each task that touches `lib/`. In stage 1 it failed at the end, on forms no other test catches: assigning to a `foreach` variable, `$x[0]->m` in a loop's test, `[ $a->@*, $b->@* ]`.
- Refuse by name before anything is changed or lowered. A probe that the new path takes must never print what perl does not.
- The figures are information for perigrin to judge by, not a pass mark.

## Review Focus

1. A value used in one arm only, that may die (`$d ? 1 / $d : 0`): it must not run on the other way (Task 3).
2. A read of a variable before a store in an arm, printed after the join: it must give the old value (Task 5).
3. `//` and `||` keep the left side's own value, not its truth: `0 // 5`, `"0.0" || 5`, `"" || "x"` (Task 3).
4. Strings with characters past 0xFF joined to bytes: the same bytes as perl's, or a stop by name (Task 4).
5. `++` on a string (`"az"`, `"Zz"`, `"a9"`, `""`), on undef and past IV_MAX (Task 4).

## Files

| File | Is |
|---|---|
| `lib/Chalk/Target/LLVM/Sequence.pm` | New: the nodes one family writes for one T1 node, as it writes them |
| `lib/Chalk/Target/LLVM/Order/Block.pm` | New: one block of T1 nodes, and where it goes next |
| `lib/Chalk/Target/LLVM/Order.pm` | Changed: blocks, by `Choices` and `Schedule` |
| `lib/Chalk/Target/LLVM/Repr.pm` | Changed: the types of merges, strings and variables |
| `lib/Chalk/Target/LLVM/Assembler.pm` | Changed: several blocks, phis, globals |
| `lib/Chalk/Target/LLVM/Piece.pm`, `Node.pm` | Changed: strings by the attribute they number, globals |
| `lib/Chalk/Target/LLVM/Lowering/Strings.pm`, `Lowering/Logic.pm`, `Lowering/Variables.pm` | New families |
| `tools/t2-new-probes.pl` | New: the probes through the new path, against perl |
| `t/bootstrap/ir/t2-new-{sequence,blocks,strings,variables,probes}.t` | New tests |

---

### Task 1: The probes through the new path

**Files:** Create `tools/t2-new-probes.pl`, `t/bootstrap/ir/t2-new-probes.t`.

**Interfaces:**
- Consumes: `Chalk::Test::NewPath` (`text`, `run`, `perl`); `t/data/audit-probes/*.pl`, `BASELINE.tsv` (name, verdict of the old builder).
- Produces: `tools/t2-new-probes.pl [--jobs N] [--every N] [--out FILE] [NAME ...]`. A line per probe, `NAME TAB VERDICT TAB WHY`, sorted by name; then the counts, and the ten most frequent refusals. Verdicts: `SAME`, `WRONG` (stdout or exit status not perl's), `REFUSED` (`T2: out of its slices (WHY)`), `BROKE` (any other death, or `lli` rejecting the module), `NO GRAPH`. Exit 1 on any `WRONG` or `BROKE`.

- [ ] **Step 1: Write the failing test.** `t2-new-probes.t` runs the tool on `ag10 ag11` (taken today) and `ag1` (refused today); asserts the verdicts `SAME`, `SAME`, `REFUSED` with `the operation EntryWrite`, and exit 0.
- [ ] **Step 2:** Run `prove -Ilib t/bootstrap/ir/t2-new-probes.t`. Expected: fails, no such tool.
- [ ] **Step 3: Write the tool.** Fork `--jobs` children, each a share of the names. Compile first; run perl and `lli` only on what is taken, each under a 20 s limit.
- [ ] **Step 4:** The test passes. Then `perl -Ilib -It/lib tools/t2-new-probes.pl --jobs 4 --every 26`: note the counts. The sample behind this plan took 9 of 997; it compiled them and did not run them.
- [ ] **Step 5:** Commit.

### Task 2: A sequence of nodes

**Files:** Create `Sequence.pm`, `t2-new-sequence.t`. Modify `Piece.pm`, `Node.pm`, `Assembler.pm`, all of `Lowering/`.

**Interfaces:**
- Produces: `Chalk::Target::LLVM::Sequence->new` with
  - `add(%node) -> node`: makes an LLVM node, keeps it, returns it;
  - `string($node, $attribute, $text, $box = false) -> $node`: that attribute is the number of the string constant `$text`;
  - `take($piece) -> $piece->result`: the piece's nodes and strings, next;
  - `piece($result = undef) -> Piece`.
- `Piece->strings` holds `[ $node, $attribute, $text, $box ]`. `Node->set_string_id($attribute, $n)`. This settles the assessment's A4: a node with two numbers (`id` and `pkid`) has two entries, and the shared node classes keep printing as they do.
- `Piece->then` goes, if nothing calls it after Step 3.

A family's `lower` makes a `Sequence`, returns its piece, and hands it to nobody: the object that changes never leaves the method that made it.

- [ ] **Step 1: Write the failing test:** order kept across `add`, `take`, `add`; `take` returns the piece's result; two strings of one node; `piece` twice gives two pieces, and an `add` after the first leaves that one as it was.
- [ ] **Step 2:** Run it. Expected: fails, no `Sequence.pm`.
- [ ] **Step 3:** Write it; rewrite the five families with it. `<=>` (`Comparisons::_order`) should lose both closures.
- [ ] **Step 4:** `prove -j4 -Ilib t/bootstrap/ir/t2-new-*.t` passes, with no test of what a program prints edited.
- [ ] **Step 5: Count**, as in stage 1, alone on the machine and twice. Stage 1 gave 1% overlap, all in `Convert::make`. Record the figure whatever it is.
- [ ] **Step 6:** `son-compare.t` passes. Commit.

### Task 3: Blocks and choices

**Files:** Create `Order/Block.pm`, `t2-new-blocks.t`. Modify `Order.pm`, `Repr.pm`, `Assembler.pm`, `t2-new-order.t`, `t2-new-repr.t`.

**Interfaces:**
- `Order->blocks`: `Order::Block` objects, the entry first, each after every block that goes to it. A block has `nodes` (T1 nodes to lower, in order), `phis` (T1), `test` (the T1 value an `If` branches on, or undef) and `next` (none, one, or two blocks: true, then false). `Order->nodes` stays: the nodes of all blocks in order, phis included.
- `Order->way($phi, $block) -> T1 node`: the value `$phi` has when control comes from `$block`.
- `Lowering::Convert->truth($node) -> Piece`: an `i1`.

How it is made, in this order: refuse what no family lowers and any `Loop`, `Exc`, `Unwind` or phase block; run `Choices->new( nodes => \@nodes )->branched`; build the blocks along the control nodes; put each pinned node in its block and each floating one at `Schedule->place`, operands first within a block; refuse a node that has uses and no place. A choice that `Choices` leaves alone (it picks a variable) is refused by the first rule, run again.

- [ ] **Step 1: Write the failing tests.** Through the new path and perl, each with `my $x = $ENV{T2_NEW_NONE}` or a like value B::SoN cannot fold, so check the graph has an `If`:
  - `$d ? 1 / $d : 0` for zero and not, and a `1 / $d` in the arm that runs: perl's message and exit status 255;
  - `//`, `||`, `&&` with `0`, `""`, `"0.0"`, undef on the left, printed;
  - a choice in an arm of a choice; one as the test of another; one used twice; a constant used in both arms and after the join;
  - `if`/`else` and `unless` with a `print` in each arm, one arm empty, one if after another, one inside another;
  - an arm an integer and the other a string or `0.5`: printed as perl does.

  And on `Order`: every operand is in the same block and earlier, or in a block all ways to this one pass through; a loop, an `eval` and a choice of variables are each refused by name.
- [ ] **Step 2:** Run them. Expected: refused, `control that is not one straight line`. (`EnvRead` is refused too: it needs the runtime's `%ENV` class, so the undef must come from elsewhere if the environment read cannot be used; `my ($x) = undef` is folded. Find the source first, and record it as a ruling.)
- [ ] **Step 3: `Order` and `Order::Block`.**
- [ ] **Step 4: `Repr`:** a phi is a machine type (`i64`, `double`, `i1`, `%Str`) only where every way in is that type, else a `%Slot`. No loop, so each way's type is known first. `t2-new-repr.t` compares with the old builder's `type_of`: rule on each difference, and where the new type is wider say why.
- [ ] **Step 5: `Assembler`:** an LLVM block for each; a way in is converted to the phi's type at the end of the block it comes from; `ret`, `br` or `condbr` ends each; `Ownership` gets all of them.
- [ ] **Step 6:** All `t2-new-*.t` pass, and `tools/t2-new-probes.pl --every 26` shows no `WRONG` and no `BROKE`. `son-compare.t` passes. Commit.

### Task 4: Strings, truth and steps

**Files:** Create `Lowering/Strings.pm`, `Lowering/Logic.pm`, `t2-new-strings.t`. Modify `Repr.pm`, `Lowering/Arithmetic.pm`, `Assembler.pm`.

**Interfaces:** families as before, `ops` and `lower($node, $type, @operands) -> Piece`.
- `Strings`: `Concat`, `Repeat` (of a scalar), `Length`, `StrCmp`, `StrEq`, `StrNe`, `StrLt`, `StrGt`, `StrLe`, `StrGe`.
- `Logic`: `Not`, `Defined`.
- `Arithmetic` gains `Power`, `Increment`, `Decrement`.

Types: as `Shape.pm`'s `_type_rule`. A `Concat` or `Repeat` of a `%Slot` is a `%Slot` (it may be tagged utf8), else `%Str`; `Length` of what may be undef is a `%Slot`, else `i64`; `Power`, `Increment` and `Decrement` are `%Slot`. The runtime calls are those `Values.pm` makes (`of_strings` picks the form that reads the tag).

- [ ] **Step 1: Write the failing tests**, each program against perl: every comparison on `"a"/"b"`, `"10"/"9"`, `""/"0"`; `.` and `x` with numbers, undef, a count of `-1` and `"3abc"`; `length` of undef, `""` and `"\x{263a}"`; `"\xe9" . "\x{263a}"` compared by `length` and `eq`; `++` on the strings of Review Focus 5, on `9223372036854775807` and `1.5`; `--` on `"az"`; `2 ** 0.5`, `2 ** 62`, `(-8) ** 3`; `!` of `""`, `0`, `"0.0"` and undef.
- [ ] **Step 2:** Run. Expected: each refused, `the operation ...`.
- [ ] **Step 3:** Write the families and the type rules; add the new operations to `t2-new-repr.t`'s programs.
- [ ] **Step 4:** As Task 3, Step 6. Where perl and the old builder differ too, record it in the result and do not fix it here. Commit.

### Task 5: Scalar variables

**Files:** Create `Lowering/Variables.pm`, `t2-new-variables.t`. Modify `Order.pm`, `Repr.pm`, `Piece.pm`, `Sequence.pm`, `Assembler.pm`.

**Interfaces:**
- `Variables` lowers `VarDecl`, `Assign`, `EntryWrite` and the reads `LexicalAccess` and `EntryDef`, of scalars only.
- A variable is an operand in two ways. As a **value** it is a node like any other. As a **place** (what is stored into) it is not lowered by itself: `Order->operands` leaves it out, and the store's own lowering makes its address.
- A package scalar's address is `GAddr` of its symbol. `Sequence->global($name) -> symbol`, spelled as `Builder::global_named` spells it; `Piece->globals` lists `[ $name, $symbol ]`, and the Assembler hands them all to the printer.
- A `my` kept in memory is one `Alloca` in the entry block. `Piece->cells` names the variables a piece uses; the Assembler makes each once, at the entry's head.

Refused by name, for later parts: an array, hash or glob; a variable a closure or a reference holds, or one a named sub shares; `local`; a special variable (`$_`, `$,`, `$\`, `$!`, `$0` and the like); a tied one; an assignment to a list.

- [ ] **Step 1: Write the failing tests**, against perl: `our $x` stored, read, stored again, with a read kept from before; a `my` changed in one arm and read after the join; Review Focus 2; `$x = $x + 1` twice; `our $s = "a"; $s .= "b"`; two packages' `$x`; a variable read before any store (undef). And each refusal above, by its name.
- [ ] **Step 2:** Run. Expected: refused, `the operation ...`.
- [ ] **Step 3:** Write it. A read stands where its memory version is current: `Schedule->place` answers that; do not work it out again.
- [ ] **Step 4:** As Task 3, Step 6. Commit.

### Task 6: All the probes, the count, the result

- [ ] **Step 1:** `tools/t2-new-probes.pl --jobs 4 --out FILE` on all 25,900, in the background (about 40 minutes, from the sample's speed). Expected: no `WRONG`, no `BROKE`, about 1,200 `SAME`. Every `WRONG` is run through the old builder: wrong there too, record it; right there, fix it here, test first.
- [ ] **Step 2:** Add 40 of the probes now `SAME` to `t2-new-probes.t`, chosen to cover every operation part A takes.
- [ ] **Step 3:** The count, on the same program and on one with a branch, a string and a variable, old builder and new, twice each.
- [ ] **Step 4:** The whole suite on the commit before Task 1 and on the last one, in two worktrees; compare file by file. Nothing that passed may fail or skip.
- [ ] **Step 5:** One independent review of the branch, with Review Focus above; one pass of fixes.
- [ ] **Step 6:** `docs/plans/<date>-llvm-builder-stage-2a-result.md`: the probe verdicts, the ten most frequent refusals (they order part B), the count, how it was to write, what is wrong and not fixed. Commit, push. **Stop: perigrin decides on part B.**

## Left out

- `EnvRead`, bitwise operators, `sprintf` and every builtin call: part B, with the runtime classes they need.
- The wrong answers stage 1 found in the runtime and T1: shared code, still not changed.
- The two-pass type design in the repository (the assessment's A9): it belongs to the type passes' own plan.
