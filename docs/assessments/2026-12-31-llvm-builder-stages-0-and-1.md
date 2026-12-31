# Assessment: LLVM Builder, Stages 0 and 1

**Recommendation: accept**, at revision 92918348 (round 3). No objection is outstanding: every blocking finding was released by its raiser, and round 3 raised no new one that anyone held.

**This is the assessment's acceptance only. perigrin's go-ahead to build is separate and has not been given.**

| | |
|---|---|
| Subject | [the plan](../plans/2026-12-31-llvm-builder-stages-0-and-1.md), which implements [the design](../specs/2026-12-31-llvm-builder-redesign.md) |
| Revisions | round 1: 1195080c; round 2: 6f58f6c5; round 3: 92918348 |
| Participants | codebase, architecture, execution (rounds 1 to 3); fresh (joined in round 2, resumed in round 3); fresh3 (round 3). All were dispatched as fresh subagents, and all reported in every round they sat in |
| Recommendations | round 1: modify, from each; round 2: modify, from each; round 3: accept, from each |
| Author | one Claude session, which did not sit. The minute was drafted by a separate subagent |

How it was run: crochet's skills could not be loaded in the running session, so their installed files were followed from disk. The codebase participant applied `paad:pushback`'s critique rules; there was no interactive session with the owner. Each participant has checked its own rows of this minute and confirmed them, with two corrections, made here.

During round 1 perigrin ruled on the count: "There's no pass fail mark exactly. It's a information that we use then to judge manually." and "Maintainability is more important than speed." The plan and the design were changed to say so before round 2.

## The three axes

1. **Codebase: aligned at 92918348.** execution and fresh each built Tasks 2 to 6 as throwaway code; codebase ran the same path in one script that borrowed today's `_type_rule`. In all three every program of Task 6 gave perl's stdout and exit status. In execution's and fresh's builds `Repr` agreed with today's builder on every node compared. Round 1 found statements that were wrong or could not pass (C1 to C5, E1 to E5); all are released.
2. **Architecture: no conflict held.** The class guard passes with the new files, and the outside-modules guard names only `Constant.pm bytes`, which failed before the plan (F1). `docs/architecture/ir-and-lowering.md` says choosing a representation and converting to it "must be one decision"; architecture saw no conflict in effect (A8). The rule against changing T1 nodes is kept, now that `Repr` does not run the interval analysis (A7).
3. **Direction: aligned, with limits on what stage 1 can show.** Constraint 6 of CLAUDE.md already asks for classes. In architecture's prototypes the largest group of subs that call each other was 0 for the plan's shape and 2 for the old way; it is 143 of 356 in today's builder. execution found that each family could be written alone, at the cost of threading pieces by hand (E9). Stage 1 covers the builder's simplest operations and replaces little of the large group, so its evidence for approach B is weak (A3). No issue covers the redesign, and no step says what happens to the new files after a "no" (A5).

## Requirements against the code

From codebase's round 1 table, at 1195080c. The table was not redone later; the notes show which findings have since been released.

**Blocking:** none.

**Missing (new work)**
- `Piece` and `Assembler`: no such files; nothing in the way.
- `Order`: the rule holds, because B::SoN pins a division that must die early.
- `set_string_id`: one method on `Node.pm`.

**Partial (extend existing)**
- Counting tool: in `tools/count/`; the baseline is not yet written (C5, released).
- Constants and Print rules: in `Builder/Values.pm` and `Builder/Control.pm` (C1 and C3, released).
- `Repr`: `_type_rule` runs without the builder's state (C4, released).

**Ready**
- Perl, perl5-son and `lli`.
- LLVM node classes for every listed operation: `Node/Values.pm`, `Node/Strings.pm`.
- `Ownership` and `Printer`, usable without the builder.
- Arithmetic, comparison and conversion rules.
- Refusal of phase blocks and unsupported operations.

## The ledger

"Revision" is where the finding was raised, then where it was closed. "In the text" means that a participant reported the subject now answers it. Rows with status **open** are handed on below. fresh and fresh3 both numbered from F1, so fresh3's rows carry its name.

| id | raiser | round | class | section | consequence if it ships | evidence | status | revision |
|---|---|---|---|---|---|---|---|---|
| C1 | codebase | 1 | blocking | Task 3, Constants | A regex or reference constant compiles to a wrong answer, silently | `print qr/x/`: perl `(?^:x)`, prototype empty | released r2; attacked again r3, stands | 1195080c, 6f58f6c5 |
| C2 | codebase | 1 | blocking | Tasks 2, 3 tests | List assertions fail on correct code | `is [1,2],[1,2]` is not ok in Test::Chalk | released r2 | 1195080c, 6f58f6c5 |
| C3 | codebase | 1 | blocking | Task 3, Print | Wrong source named; using print's value crashes | `my $r = print "x"; print $r` died in the prototype | released r2 | 1195080c, 6f58f6c5 |
| C4 | codebase | 1 | blocking | Tasks 4, 5 | `Order`, `Repr` and the test do not fit together | Return's shape is a SCALAR ref (`Shape.pm:20`) | released r2 | 1195080c, 6f58f6c5 |
| C5 | codebase | 1 | blocking | Tasks 1, 7 | Task 1 is stale; "the same figures" fails | `Regex.pm` twice: 1054 then 998 calls | released r2 | 1195080c, 6f58f6c5 |
| C6 | codebase | 1 | residual | Task 4 | The new path is never tested on an untouched graph | `run_detail` lowers what the selector returns | in the text, r2 (see E2) | 1195080c, 6f58f6c5 |
| C7 | codebase | 1 | residual | Task 7 step 3 | T2 tests skip unnoticed | 58 files name the pvm perl; at least 17 skip without it | in the text, r2 | 1195080c, 6f58f6c5 |
| C8 | codebase | 2 | blocking | Task 7 step 1; Task 5 | The two drivers lower different operations, and the check misses it | No intervals: 4 `t2_slot_*` calls; both print 4.5, 1 | released r3 | 6f58f6c5, 92918348 |
| C9 | codebase | 2 | residual | Task 3, Constants | Folded comparisons such as `print 1 == 1` are refused | Boolean constants are not in the list | in the text, r3 (see E10) | 6f58f6c5, 92918348 |
| E1 | execution | 1 | blocking | Tasks 2, 3 tests | As C2 | `is` fails and `is_deeply` passes on the same lists | released r2 | 1195080c, 6f58f6c5 |
| E2 | execution | 1 | blocking | Tasks 4 to 6 | A `Repr` that does nothing passes | `$n->shape('type')` in its place: 0 failures | released r2; attacked again r3, stands | 1195080c, 6f58f6c5 |
| E2, note | execution | 3 | residual "at most" | Task 5 | A `Repr` that reads the old shapes when asked passes Task 5 | 0 failures there; fails all nine Task 6 programs | **open** | 92918348 |
| E3 | execution | 1 | blocking | Tasks 4 to 6 | Task 5 fails if `nodes` holds Start and Return | 6 nodes fail with them, none without | released r2 | 1195080c, 6f58f6c5 |
| E4 | execution | 1 | blocking | Tasks 1, 7 | The count cannot show what the Goal says | `tested` counts any method call on a parameter (`calls.c`) | released r2 | 1195080c, 6f58f6c5 |
| E5 | execution | 1 | blocking | Tasks 1, 7 | "The same figures" is not promised by the tool | README: 90 s limit, partial count | released r2 | 1195080c, 6f58f6c5 |
| E6 | execution | 1 | residual | Task 6 programs | An `Order` that skips pinned divisions passes every program | `my $q = 1 / $z` before a print shows it | **open**; not promoted. codebase and architecture (r2) would put it in the plan | 1195080c |
| E7 | execution | 1 | residual | Task 6 | The tests cannot see a missing drop | All programs pass without `Ownership->place` | **open** | 1195080c |
| E8 | execution | 1 | residual | Tasks 1, 7 | Figures worked out by hand; a small class may have no row | Tool prints one row per file, none for no calls | **open** in part: `--own` and the checkout are now in the plan | 1195080c |
| E9 | execution | 1 | residual | Task 7 result | The cost of the shape goes unreported | Each `lower` threads a piece by hand; worst in `<=>` | **open** | 1195080c |
| E10 | execution | 2 | blocking | Task 3, Constants | As C9; the text contradicts the Goal | `print 1 == 1; print 1 < 2;` dies; perl prints `11` | released r3 | 6f58f6c5, 92918348 |
| E11 | execution | 2 | residual | Task 7 step 1 | As C8 | Old `add i64`, new `t2_slot_add` | in the text, r3 | 6f58f6c5, 92918348 |
| E12 | execution | 2 | residual | Task 7 | "92% to 32%, 65% without" cannot be traced | 65% is in no round 1 report | in the text, r3 (sentence gone) | 6f58f6c5, 92918348 |
| A1 | architecture | 1 | blocking | Tasks 1, 7 | The printed figure ranks the two shapes backwards | Tool's line 2% against 32%; own subs 93% against 49% | released r2; attacked again r3, stands | 1195080c, 6f58f6c5 |
| A1, correction | architecture | 3 | correction | its own round 2 report | "Rhei reads the new path in about a second" would mislead as a forecast | True of its small prototype only; fresh's full build stopped after 40 s | corrected by its raiser; **open** as a caution | 92918348 |
| A2 | architecture | 1 | blocking | Tasks 1, 7 | As C5 | `Values.pm` twice: 1,293 then 1,458 calls | released r2 | 1195080c, 6f58f6c5 |
| A3 | architecture | 1 | blocking | Task 7; design, "Open" 2 | Stage 1 ends without the evidence on the recursive group | Neither reported percentage is a group's size | released r2 | 1195080c, 6f58f6c5 |
| A4 | architecture | 1 | residual | Tasks 2, 6 | `strings` keeps two ways to one node, and cannot serve two string numbers | `Node/Memory.pm:62,69,76` need `id` and `pkid` | **open**, sent to the stage 2 plan | 1195080c |
| A5 | architecture | 1 | residual | Task 7 | After a "no", nine modules stay, reached only by tests; copied rules drift | No step, no issue; nine builder commits in two days | **open** | 1195080c |
| A6 | architecture | 1 | residual | Task 6 | Whether T2 compiles the new classes is first seen at stage 4 | Only tests reach them | **open** | 1195080c |
| A7 | architecture | 1 | residual, stood aside | Global Constraints; Task 5 | The text contradicts itself on changing T1 nodes | Grounds: the loader already ran the analysis, so nothing is written | in the text, r2 (call dropped) | 1195080c, 6f58f6c5 |
| A8 | architecture | 1 | residual | `Repr`, `Convert` | The "one decision" question comes back | `ir-and-lowering.md:271-275`; no conflict in effect | **open** | 1195080c |
| A9 | architecture | 1 | residual | the design | A reader finds the older design in force | The two-pass design is only a link; the flow-types spec has no note | **open** | 1195080c |
| B1 | architecture | 2 | blocking | Task 7, third bullet | New figures are compared with one made another way | Without readers it is 43%; 65% also leaves out `__ANON__` | released r3 (sentence gone) | 6f58f6c5, 92918348 |
| B2 | architecture | 2 | blocking | design, "Why" | The design's figures carry more weight than they have | All five files stopped at a limit, not only the largest | released r3 | 6f58f6c5, 92918348 |
| R1 | architecture | 2 | residual | Task 7 result | The old 41% is read as a figure for lowering | `value` and `_value` are not in the 205 calls | in the text, r3 | 6f58f6c5, 92918348 |
| R2 | architecture | 2 | residual | Task 1; design | 143 and "at least 102" look like a change | `groups.pl` takes any `->name`; `$b->` and `$self->` alone give 102 | **open**. fresh (r3): 143 does not contradict "at least 102" | 6f58f6c5 |
| R3 | architecture | 2 | residual | Tasks 5, 7 | As C8 | `int_is_iv` false before the analysis, true after | in the text, r3 | 6f58f6c5, 92918348 |
| F1 | fresh | 2 | blocking | Task 6 step 5 | "Expected: PASS" cannot be met | `Constant.pm:34`, `use bytes`, already fails the guard | released r3 | 6f58f6c5, 92918348 |
| F2 | fresh | 2 | residual | Task 7 step 1 | As C8 | Boxed without intervals; its count was the same both ways | in the text, r3 | 6f58f6c5, 92918348 |
| F3 | fresh | 2 | residual | Task 7 | Only the old side is said to be read in part | Its new side stopped at `Flow/Type.pm:140` after 40 s | in the text, r3 | 6f58f6c5, 92918348 |
| F4 | fresh | 2 | residual | Task 7 | "From 92%" does not say of what | Task 1 gives 41% for the old builder | in the text, r3 (sentence gone) | 6f58f6c5, 92918348 |
| F5 | fresh | 2 | blocking by class, stood aside | Task 6 | A reader learns a rule the code does not keep | `Calls.pm:1649` also calls `set_name`. Grounds: no step depends on it | released r3 | 6f58f6c5, 92918348 |
| fresh3-F1 | fresh3 | 3 | blocking by class, stood aside | Task 7 step 3 | The result may say "every test" with about 150 files not run | `find t -name '*.t'`. Grounds: only `Node.pm` changes in production; the tree-wide guards and T2 tests are run | **open** | 92918348 |
| fresh3-F2 | fresh3 | 3 | residual | Task 4; "What the spec asks that waits" | `Order` is taken for the design's placement (point 3) | It does not use `Schedule.pm`, and the table does not say so | **open** | 92918348 |

execution's round 1 suggestion to delete `may_die` from `Piece` was taken at 6f58f6c5. It was not raised as a finding.

## For the implementer

**Task 1**
- R2: in the baseline, say that `groups.pl` counts any `->name` as a call and merges subs of one name. Following only `$b->` and `$self->` gives the design's 102.

**Task 4**
- fresh3-F2: say in the result that `Order` is not the design's placement on `Schedule.pm`. It has one chain, with no arms or loops to place in.

**Task 5**
- E2, note: ask `Repr` for every type before the old builder lowers the graph, and compare afterwards.
- A8: say in `Repr.pm` that types are settled first and `Convert` works from the node's actual type, as today's builder does (`docs/architecture/ir-and-lowering.md:271-275`).

**Task 6**
- E6: add the program `my $z = 0; my $q = 1 / $z; print "before\n"; print $q;`. It must die before printing.
- E7: add a test that fails when the `Ownership->place` call is removed.
- A6: run `tools/self-host.pl` on the `t2-new-*.t` files and record the result.
- A5: run the existing arithmetic tests through both paths, so that a later fix to the old rules is not missed in the copy.
- From fresh3's checks: keep any divisor that may be zero out of the byte-identical test. Its message puts the temporary file's path in the text.

**Task 7**
- fresh3-F1: run `prove -r t` on both commits, or write "the T2 tests and the style guards" in place of "every test".
- E8: check that each new class has a row in the count; the tool prints none where it looked at no calls.
- E9: report the cost of threading pieces by hand, with `<=>` as the example.
- A1, correction: do not forecast that the new side is read quickly or whole. Two prototypes gave 28 to 32% and 0% overlap, so say that the figure depends on how the classes are written.
- A5: say that a "no" means deleting the new files in the same commit as the result. Open an issue for the redesign. Offer perigrin the choice of a new path that takes what it can and falls back to the old.

**Stage 2 plan, and the design**
- A4: settle how a node gets two string numbers (`id` and `pkid`). architecture's suggestion: the printer looks the number up by text, and `set_string_id` goes.
- A9: bring the two-pass design into the repository, and note in `docs/specs/2026-12-29-flow-types-design.md` what it replaces.

## What was not examined

- The design's stages 2 to 5, and its figures of 85 to 100% and 38 to 87%. Some of the five files behind them were run again, in part, to test repeatability and where the reading stops.
- The count at 92918348. Only architecture ran `drive-old.pl` through it (round 2: 205 calls, against the plan's 207); fresh counted its own build. The others took the figures on trust.
- The full test suite, and Task 7 step 3's comparison.
- Building Perl and perl5-son from the Environment steps.
- Whether T2 compiles the new classes (`tools/self-host.pl` was not run).
- The two-pass design's claude.ai link (fresh3), and the `silent-nine` branch (architecture).
- The first of the owner's two quotations in the design; architecture could not find its source in what it was given.
- The new files themselves: every result above comes from throwaway builds.
