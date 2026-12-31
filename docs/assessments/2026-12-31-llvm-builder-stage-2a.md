# Assessment: LLVM Builder, Stage 2, Part A

**Recommendation: accept**, at revision d25edc152 (round 3). No blocking finding is held: each was released by its raiser, round 3 raised none, and no residual was promoted.

**This is the assessment's acceptance only. perigrin's go-ahead to build is separate and has not been given.**

| | |
|---|---|
| Subject | [the plan](../plans/2026-12-31-llvm-builder-stage-2a.md), which implements part of [the design](../specs/2026-12-31-llvm-builder-redesign.md) |
| Revisions | round 1: ec623dce6; round 2: 09704cc03; round 3: d25edc152 |
| Participants | codebase, architecture, execution (rounds 1 to 3); fresh (rounds 2 and 3, first without the earlier findings); fresh3 (round 3, without them). Fresh subagents; all reported in every round they sat in |
| Recommendations | round 1: modify, from each; round 2: accept from three, modify from execution; round 3: accept, from each |
| Author and drafter | One Claude session wrote the plan and this record, and did not sit. **The participants have not checked this record**, which the protocol asks for; it is made from their reports |

## The three axes

1. **Codebase: aligned.** execution built tasks 3 to 5 as throwaway code with `Choices.pm` and `Schedule.pm` unchanged. All 46 probes that part A should take gave perl's output. So did about 900 of 1,200 other programs, most of the rest being refused or giving no graph; the few differences are the old builder's too. fresh3 built the probe tool: 9 of 997 taken today, no wrong answer, about 32 minutes for all 25,900 with four jobs.
2. **Architecture: aligned.** Blocks come from passes that exist, only the Assembler's state changes, and the one change to T1 is stated. Loops, evals and subs look like additions to these classes, by reading (A7).
3. **Direction: aligned.** Part A takes about 5% of the probes; it is worth doing as the base. No slice that leaves it out does better, and containers before subs is the better order (architecture's figures). It does not answer the design's open question about the 143-sub group: only part C does.

## Blocking findings, all released

| Id | Raised | What was wrong | Answer |
|---|---|---|---|
| C1, E3 | 1 | Task 4 gave new families operations that stage 1 already lowers | Removed from Task 4; tests kept |
| C2, A3, E2 | 1 | Task 3 tests `//`, which `Choices` turns into a `Defined` that only Task 4 lowered | `Defined` moved to Task 3 |
| C3, A1, C4, E1 | 1 | The refusal rules refused every choice, and 12 of the 46 programs for dead nodes | Choices let through; only reached nodes are judged |
| A2 | 1 | "Refuse before anything is changed" is untrue once `Choices` has run | Says what holds |
| A4 | 1 | Two items of the design were dropped without a word | "Left out" says which part takes each |
| C5, E4 | 1 | `package A;` leaves a `PackageMark` that nothing lowered | `Order` passes over it |
| E12 | 2 | The rule for reached nodes let loops through (made by round 1's answer) | `Loop`, `Exc`, `Unwind` are refused anywhere in the graph |
| E13 | 2 | A test of Task 1 would break in Task 5 | It no longer names the reason |

## For whoever builds it: residual findings

| Task | Do |
|---|---|
| 2 | Change `t2-new-piece.t` with `Piece` (F2) |
| 3 | Look for `Loop`, `Exc` and `Unwind` in `Chalk::IR::Graph::own_nodes`, not a graph's `component`, which can leave out the way a die takes (N5) |
| 3 | Where `Schedule->place` names an `If`, "just after" is the end of that `If`'s block, before the branch (A11) |
| 3 | Refuse also on `Schedule->problems` for reached nodes, and keep refusing a fork that is not an `If` (E11, fresh R1, R3) |
| 3 | Test the refusal of an `eval` with one that can die (fresh, round 3) |
| 4 | Write the tests with variables: `"x" x 3`, `2 ** 0.5` and `length "abc"` are folded before chalk sees them (F1) |
| 5 | **Refuse `$@` by name.** An eval that cannot die has no `Exc`, and only its stores to `$@` show it. Test: `our $x = 1; eval { $x = 2; print "a" }; print $x` (E15, N1, A10) |
| 5 | A package scalar's read is always a `%Slot`, whatever its stamp (`Shape.pm:333`); add such programs to `t2-new-repr.t` (fresh R6) |
| 5 | Step 2's "refused" is untrue of the tests that use only a `my`: they pass after Task 3 (E14, N3) |
| 5 | `our ($x, $y) = (1, 2)` arrives as two plain stores and is taken; the refusal of a list assignment needs another test (N2, fresh R4) |
| 6 | The tool exits 1 on any `WRONG`, and `BASELINE.tsv` has none. One that the old builder shares is recorded, and the run judged by hand (N4, A12) |
| 6 | The second program of the count needs new drivers in `tools/count/` (F3) |
| 6 | Count `Choices.pm` and the old subs it reaches (`_is_list`, `_settle`, `_type_rule`) in the group (A6) |
| B, C | One place for each node, where the old builder may make a value at several points: 5 of 876 graphs have a problem with it, all `Count` (A5) |

Two notes on wording: "no value leads to one" is untrue of an `Exc`, which the store to `$@` reads (E17); the rule is right. And `print $strict::VERSION` prints nothing where perl prints 1.14, in the old builder too (fresh R5).

## Not checked by anyone

`son-compare.t` on code like part A's, leaks in what is compiled, the count with Rhei, and what `silent-nine` changes in `Calls.pm`.
