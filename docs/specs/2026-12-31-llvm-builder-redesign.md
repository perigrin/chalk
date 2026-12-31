# The LLVM builder, redesigned

**Status: APPROVED by perigrin, 2026-12-31. Stages 0 and 1 are built.** Plan for stages
0 and 1: `docs/plans/2026-12-31-llvm-builder-stages-0-and-1.md`.

Scope: `lib/Chalk/Target/LLVM/Builder.pm` and `lib/Chalk/Target/LLVM/Builder/*.pm`,
and what blesses or reads the builder (`Lower.pm`, `Printer.pm`, `Choices.pm`).

## Why

- perigrin does not like how the subsystem was implemented, and wants all of it
  redone. Its current architecture "has hampered our speed on other
  implementation changes" (perigrin, 2026-12-31): the speed at which changes get
  made, not that of the code.
- Chalk's type inference is moving to two passes built on per-sub summaries
  (design: https://claude.ai/artifact/3tea3EQgAtKVRfESUcGDWh). T2 compiles
  itself, so the builder is also a program those passes must type.
- A type-analysis count found 85 to 100% of calls in Calls, Control, Regex,
  Values and Variables hard to answer from a per-sub summary, and in 38 to 87%
  of calls the sub changes data that can be reached in two ways. That was at
  5b84640c, each file read alone and only in part: all five stopped at a limit
  (`tools/count/`).
- Constraint 6 of CLAUDE.md (all classes, no packages) already requires the
  builder to stop being one blessed hash over 8 files.

## What is there today

Counted by a text scan at 2a6b0826: approximate, and no code was run.

| Finding | Count |
|---|---|
| Subs in the builder's files | 356 |
| Method calls on `$b` | about 2,400 |
| ... of which `emit` | 834 |
| Keys of `$b->{fn}` / other keys of `$b` | 72 / 49 |
| Keys of `$b->{fn}` set with `local`: hidden arguments | 27 |
| Program-wide facts cached on `$b` when first asked | 23 |
| Largest group of subs that call each other | at least 102 |

Three causes, not one:

1. **Shared state.** `emit` is about a third of the calls on `$b`. The rest
   read or set the memo, the flags and the cached facts.
2. **Two ways to one thing.** `new_block` puts a block in `{fn}{blocks}` and in
   `{fn}{cur}`, and `emit` writes through `cur`. `func` puts a record in
   `{funcs}` and makes it `{fn}`.
3. **Recursion on demand.** `value` lowers its operands when asked, and `func`
   builds a sub inside its first caller. The inference design solves a
   recursive group together, so a large one gains little from summaries. In the
   scan, cutting any single sub out left a group of at least 62.

## Approaches

| | A. Keep on-demand lowering | B. Place first, then lower (proposed) |
|---|---|---|
| How | Same recursion; subs return pieces, and the memo with them | Each node gets its place first; one loop lowers each after its operands |
| Output | Can stay byte-identical | Instruction order changes; tests compare behaviour |
| Recursive group | Stays | Should mostly go; not measured |
| Risk | Lower | Higher |

Returning pieces of IR (perigrin's idea) is part of both. Alone it removes
cause 2 but not cause 3, and the memo must then be passed and returned too.

## Decided

- **The new builder may reorder LLVM instructions, as long as compiled programs
  behave the same** (perigrin, 2026-12-31). So B is possible, and each stage is
  checked by what compiled programs do, not by comparing the LLVM text with the
  old builder's. Two runs of the new builder on one program must still give
  byte-identical text (CLAUDE.md, determinism).

- **Maintainability is more important than speed, and the change is worth it even
  if the type-analysis count gets no better or things get much slower**
  (perigrin, 2026-12-31). The count is information for perigrin to judge by, not
  a pass mark.

## The design (B)

1. **Program facts.** The answers now cached on `$b` (`ties`, `destroys`,
   `topic_alias`, ...) are worked out once, before lowering, into one
   read-only object.
2. **How each node is wanted.** A pass records, for each use, whether it takes
   a value, an alias, an array or a truth test. This replaces most of the
   `local` flags (`writing`, `alias_strict`, `elem_read`, ...).
3. **Placement.** Every node gets a point, building on `Schedule.pm`, which
   already finds the early and late points of floating nodes.
4. **Lowering.** One small class per family of operations. A method takes a
   node and its lowered operands and returns a piece: instructions, a result,
   and any new blocks. It changes nothing else.
5. **Assembly.** One assembler owns all state that changes: blocks, string
   numbers, global and function names. Subs to build wait in its queue.

Constraints kept: T1 is not mutated by lowering, a program T2 cannot take is
refused by name, output is deterministic, signatures everywhere, no outside
modules.

## Stages

| Stage | Work | Passes when |
|---|---|---|
| 0 | Perl 5.44, perl5-son and the counting tool in one place; a baseline count of today's builder | The count and the T2 tests run on today's builder |
| 1 | Beside the old builder: the piece, the assembler, arithmetic and comparisons | Same behaviour as today on programs that use only these |
| 2 | Values, Shape, Variables, Containers, in parts: `docs/plans/2026-12-31-llvm-builder-stage-2a.md` | As stage 1, on their tests |
| 3 | Control and Regex | As stage 1, on their tests |
| 4 | Calls, and the queue of subs | All T2 tests, and T2 compiles itself |
| 5 | The old builder deleted | The builder and `Lower.pm` are off the list in `style-every-module-is-a-class.t` |

Work pauses after stage 1: perigrin sees the figures and decides on stage 2.

`Calls.pm` goes late because the bson session is changing it on `silent-nine`.
That branch is not on GitHub, so its changes have not been read here.

## Not in scope

The type passes themselves, the runtime (`Runtime.pm`, `Impl.ll`), new Perl
features in T2, and faster generated code.

## Open

Does B shrink the recursive group enough? Stage 1 gives the first evidence, and
only a little: it replaces a small part of that group.
