# The LLVM builder, redesigned

**Status: DRAFT, 2026-12-31. Not approved; nothing is built.** The approach
below is a recommendation. The decision it turns on (may the instruction order
change?) is open: see "Open".

Scope: `lib/Chalk/Target/LLVM/Builder.pm` and `lib/Chalk/Target/LLVM/Builder/*.pm`,
and what blesses or reads the builder (`Lower.pm`, `Printer.pm`, `Choices.pm`).

## Why

- perigrin does not like how the subsystem was implemented, and wants all of it
  redone.
- Chalk's type inference is moving to two passes built on per-sub summaries
  (design: https://claude.ai/artifact/3tea3EQgAtKVRfESUcGDWh). T2 compiles
  itself, so the builder is also a program those passes must type.
- A type-analysis count found 85 to 100% of calls in Calls, Control, Regex,
  Values and Variables hard to answer from a per-sub summary, and in 38 to 87%
  of calls the sub changes data that can be reached in two ways. The tool that
  counted is not in this repository: these figures have not been checked here.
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

| | A. Keep on-demand lowering | B. Place first, then lower (recommended) |
|---|---|---|
| How | Same recursion; subs return pieces, and the memo with them | Each node gets its place first; one loop lowers each after its operands |
| Output | Can stay byte-identical | Instruction order changes; tests compare behaviour |
| Recursive group | Stays | Should mostly go; not measured |
| Risk | Lower | Higher |

Returning pieces of IR (perigrin's idea) is part of both. Alone it removes
cause 2 but not cause 3, and the memo must then be passed and returned too.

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
| 0 | Perl 5.44, perl5-son and the counting tool in one place; today's figures reproduced | The count and the T2 tests run on today's builder |
| 1 | Beside the old builder: the piece, the assembler, arithmetic and comparisons | Same behaviour as today on programs that use only these, **and the count improves** |
| 2 | Values, Shape, Variables, Containers | As stage 1, on their tests |
| 3 | Control and Regex | As stage 1, on their tests |
| 4 | Calls, and the queue of subs | All T2 tests, and T2 compiles itself |
| 5 | The old builder deleted | The builder and `Lower.pm` are off the list in `style-every-module-is-a-class.t` |

If the count does not improve at stage 1, stop there and rethink.

`Calls.pm` goes late because the bson session is changing it on `silent-nine`.
That branch is not on GitHub, so its changes have not been read here.

## Not in scope

The type passes themselves, the runtime (`Runtime.pm`, `Impl.ll`), new Perl
features in T2, and faster generated code.

## Open

1. May the order of instructions change, as long as compiled programs behave
   the same? B needs yes. If no, the choice is A.
2. Where is the counting tool, and on which commit were its figures taken?
3. Does B shrink the recursive group enough? Stage 1 gives the first evidence.
