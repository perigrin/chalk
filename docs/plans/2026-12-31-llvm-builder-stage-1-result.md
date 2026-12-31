# LLVM Builder, Stage 1: What Came of It

For perigrin to judge, and to decide on stage 2. No figure here is a pass mark. [Plan](2026-12-31-llvm-builder-stages-0-and-1.md), [design](../specs/2026-12-31-llvm-builder-redesign.md), [baseline](2026-12-31-llvm-builder-count-baseline.md).

**In short.** The new path compiles straight-line programs of constants, arithmetic, comparisons and `print` as today's builder does, in nine small classes that do not call each other in a circle. The count is much better for the new path, but it is weak evidence: Rhei finishes reading neither side. The better case for going on is that each part can be changed and tested alone.

## Does it work?

- The tests `t2-new-*.t` pass: 11 whole programs give perl's stdout and exit status, and what stage 1 does not take is refused by name before anything is lowered.
- A reviewer who had not written it compared 398 programs of their own with perl. 33 differed, and today's builder differs on all 33: **no wrong answer comes from the new path**. Its types agreed with today's builder on 2,540 nodes.
- The whole of `t/bootstrap/*.t` and `t/bootstrap/ir/*.t` was run on the commit before and on the new code. 14 files fail on both, by the same tests; why was not looked into. **One failed on the new code only: `son-compare.t`, which compiles all of `lib/` with B::SoN.** Four subs of the new files were written in forms B::SoN does not take, so chalk could not have compiled itself. They are rewritten, and it passes. After that fix the new tests, the style guards and `son-compare.t` were run again, not the whole suite. The other tests outside those two directories (about 150) were not run.
- Today's builder is unchanged. The one change to code in use is a new method, `set_string_id`, on `Node.pm`.

## The figures

| | today's builder | the new path |
|---|---|---|
| How far Rhei read | stopped after 36.5 and 41.0 s, while types are settled: no lowering seen | stopped after 28.5 and 33.8 s, in the same place of T1 (`&of`), with one or two nodes lowered |
| Calls to its own subs seen | 205, 205 | 221, 217 |
| overlap | 41% | 1% (3 calls, then 2, all of `Convert::make`) |
| tested | 81% | 50% |
| The same without refusals, readers, `ops` and anonymous subs | 186 calls: 45% overlap, 89% tested | 116 and 114 calls: 2 to 3% overlap, 95% tested |
| Largest group of subs that call each other | 143 of 356 | none (`groups.pl` prints 1: `is_utf8` calls a node's method of the same name) |
| Lines | 10,001, for everything | 527, for its simplest operations |

How to read them:

- `overlap` is the one that bears on the design: a call that writes to something two ways lead to. 45% against 2 to 3% is what the design hoped for. But nearly all those calls are in `Order` and `Repr`. **Of lowering itself Rhei saw a handful of calls on the new side, where `Convert::make` overlaps in 3 of 4, and none on the old.** That is the family code, so a longer reading could come out worse.
- `tested` is not evidence. It counts any sub that calls a method on a parameter, as every `lower($node, ...)` does.
- The figure moves with small changes. Before the four subs were rewritten for B::SoN, two runs of the same design ran out of time at 94 and 97 s with 632 and 663 calls and 0% overlap. Earlier prototypes gave 28 to 32%, and 0%.
- The two sides are not the same work: today's builder also handles calls, loops and containers.
- The largest group is weak evidence too. Stage 1 replaces only a small part of the 143.

## What is still hard for Rhei

Both sides stop at `&of`, a sub in the middle of T1's types that holds outside variables, so **the next thing to change for a longer reading is there or in Rhei, not in the builder.** On the new side 86 to 87% of the time goes on carrying the program's state. Why `Convert::make` overlaps was not traced; it loops over its operands, replacing a piece each time.

`Order` reads `@PHASE_GRAPHS`, a variable of the loader that holds the *last* program loaded, not the one being lowered. A test of this stage fell into that: a reason to pass such facts in as an object in stage 2.

## How it was to write and to read

- **Better:** each family was written and tested alone, with two or three nodes made by hand. Types are settled before anything is lowered, so no lowering asks for a type and sets off another. One object changes; the rest answer.
- **Worse:** pieces are threaded by hand. `<=>` is the worst: 17 lines and two small closures, to keep what has been made so far. What stage 2 takes on (values, variables, containers, and the branches inside `?:` and `//`) makes longer sequences; it wants a better way to write such a sequence before it takes them on.
- **A cost until it replaces the old:** the rules now exist twice. A fix to the types or arithmetic in `Shape.pm` or `Values.pm` must be made in both. `t2-new-repr.t` compares the two over five programs and will catch some of that, not all.

## Wrong answers found that were there before

In today's builder and the new path alike. They are in shared code, which this plan may not change, so they are **not fixed**:

| Program (under `no warnings`) | perl | chalk | where |
|---|---|---|---|
| `my $s = "12abc"; print $s + 9223372036854775000;` | 9.22337203685477e+18 | 9223372036854775012 | the runtime: perl adds what is not a whole numeric string as a floating number |
| `my $u; print $u + 9007199254740993;` | 9.00719925474099e+15 | 9007199254740993 | the same |
| `my $n = "nan" + 0; print -$n;` | NaN | -NaN | a folded NaN reaches T1 as a string |
| `my $n = -9**9**9; print -$n;` | Inf | stops, exit 255 | the same, it seems |
| `my $x = 1e15; print $x == 1; print $x;` | 1000000000000000 | 1e+15 | perl's numeric use changes how it prints later |
| `use open qw(:std :utf8); print "\xe9";` | `\xc3\xa9` | `\xe9` | the output layer is lost |

Two more stop at run time by name, where they could be refused at build time: printing a character past 0xFF, and `-` of a string that begins with `-`.

`t/bootstrap/lib-loads-no-outside-modules.t` also failed before this work, on `use bytes` in `lib/Chalk/IR/Node/Constant.pm`.

## Not done

- Whether T2 compiles the new classes to a program that runs is not known: `t2-new-piece.t` is stopped by `Node::Alloca`, which was there before. That B::SoN takes them is (above).
- The existing arithmetic tests were not run through both paths (the assessment's A5).
- No issue is open for the redesign or for the wrong answers above.

## The choice

1. **Go on to stage 2** (values, shape, variables, containers), settling first how a long sequence of nodes is written, and how a node gets two string numbers.
2. **Go on, but let today's builder call the new path** for what it can take, so the copied rules are used and the old ones deleted as each family moves.
3. **Stop:** delete the new files in the commit that says so. Kept unused, they would drift.

**perigrin chose the first, 2026-12-31**: go on with the paths separate. Plan: `docs/plans/2026-12-31-llvm-builder-stage-2a.md`.
