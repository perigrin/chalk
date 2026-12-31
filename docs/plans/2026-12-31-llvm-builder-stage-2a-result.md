# LLVM Builder, Stage 2A: What Came of It

For perigrin to judge, and to decide on part B. No figure here is a pass mark. [Plan](2026-12-31-llvm-builder-stage-2a.md), [design](../specs/2026-12-31-llvm-builder-redesign.md), [stage 1's result](2026-12-31-llvm-builder-stage-1-result.md).

**In short.** The new builder now also takes branches and choices, strings, `**`, `++` and package scalars. No probe prints anything but what perl prints. An independent review found one serious fault that all 25,900 probes had missed; it is fixed. The count says less than it did in stage 1, because Rhei now stops before anything is lowered. Today's builder is unchanged and in use.

## Does it work?

All 25,900 audit probes, through the new builder, against perl:

| Verdict | Probes |
|---|---|
| The same output and exit status | 1,077 (the plan guessed about 1,200) |
| Another output or status | 0 |
| Stopped, naming why, where perl goes on | 2 (`uua56`, `uua57`: `-` of a string that begins with `-`; recorded as today's builder's too) |
| Refused by name | 21,384 |
| No graph, from B::SoN or the loader | 3,437 |

The full run was on the code before the review's fixes. The 1,079 that were not refused were run again on the fixed code, with the same verdicts.

**The probes are weak on what may stop a program:** of those taken, 5 hold a division and none a modulus. So they missed what the reviewer found.

### The review

A reviewer who had not written it compared about 2,020 programs with perl. 19 differed in the new builder alone, all for one reason:

- **Fixed: a value that may stop the program, written in two arms, ran where perl runs neither.** `my $d = 0; print $d ? 1 / $d : 5; print $d ? 1 / $d : 6;` died; perl prints 56. T1 has one node for the value, and its place is above both arms. Such a `/`, `%`, `x` or negation is now refused.
- **Half fixed: a division that dies too late, or never.** With `our $g = "00"`, `my $r = $g ? 1 / $g : 0;` dies in perl even if nothing reads `$r`. That is now refused. If `$r` is read later, both builders print what comes between first, and then die. The graph does not say where the division stood, so **B::SoN has to pin it**.
- Six refusals had no test. Four have one now, and one rule was deleted as it did nothing. "With no place" has none, as no graph was found that reaches it.

Run again on the fixes, 2,026 programs: 1,736 the same, 148 refused, 48 no graph, 94 different. **Each of the 94 differs in today's builder too.** The reviewer did not see the fixes; tests that failed first cover them.

### The whole suite

All of `t/bootstrap/*.t` and `t/bootstrap/ir/*.t`, on the commit before Task 1 (`1060e24fc`, 1,044 files) and on the fixed code (`1b295104d`, 1,048 files). **The same 14 files fail on both, by the same tests; nothing that passed fails or is skipped.** `son-compare.t` passes, so B::SoN takes every new file. Why the 14 fail, which stage 1 left open:

- 7 need perl5-son's compiled part, which is not built in the container used. With `SON_XS=''`, the slow way, 4 of them pass. `wire-verify.t` and `audit-probes-take-their-wires-from-the-fork-server.t` did not end within 400 s, and `audit-probes.t` was not tried: **these three have not been seen to pass here.**
- 6 have no failing test: tests marked TODO in them now pass.
- 1 really fails: `lib-loads-no-outside-modules.t`, on `use bytes` in `Constant.pm`, as before this work.

The other tests outside those two directories were not run.

## What is refused most

This orders part B.

| Refused | Probes |
|---|---|
| a loop | 7,358 |
| `ArrayLiteral` | 3,634 |
| `LexicalAccess` (a `my` kept in memory) | 3,197 |
| `Call` | 2,532 |
| an `eval` | 1,836 |
| `HashLiteral` | 1,084 |
| `local` | 296 |
| an `eval` or `try` that may catch a die | 264 |
| `PostfixDeref` | 145 |
| a `die` | 127 |

Only the first reason met is counted. A program with a loop often holds an array too, so taking loops alone will not free 7,358.

## The count

Two small programs, each read twice by Rhei `43e7536`:

| | arithmetic, today's | arithmetic, new | branch, today's | branch, new |
|---|---|---|---|---|
| Rhei read for | 46.6 and 42.1 s | 16.0 and 13.8 s | 90.7 and 90.9 s | 73.6 and 73.8 s |
| It stopped at | `&of`, in T1's types | a method called by a name in a variable, in `Choices` | its time limit | the same place in `Choices` |
| Calls to the builder's own subs | 209, 205 | 80, 80 | 500, 500 | 87, 87 |
| overlap | 40%, 41% | 0%, 0% | 32%, 32% | 0%, 0% |
| tested | 79%, 81% | 24%, 24% | 80%, 80% | 22%, 22% |

- **Do not read 0% as better than stage 1's 1%.** Rhei now stops in `Order`, before `Repr` or any family is called. Stage 1 saw a few lowerings; this sees none.
- The cause is `Choices.pm`, which the new builder now uses, and one line in it: `for my $try ( [ _at_its_branch => ... ], [ _split => ... ] )`. Two plain calls there would let Rhei read on, until `&of`. The plan left `Choices.pm` alone, so it is not done.
- The largest group of subs that call each other, by name: none among the new files' 55, and none with `Choices` added. Today's has 143 of 356. `Choices` also calls three subs of today's builder, which this scan does not follow; so the new path still leans on the old there, until stage 5.
- The last run of today's builder on the branch program had another job beside it. Its figures are those of the first run.

The new files are 916 lines, from 527.

## How it was to write

- **Better:** `Sequence` did what stage 1 asked for: families write nodes one after another and no longer thread pieces by hand. Strings, `defined` and package scalars are three files of 19 to 53 lines, and no other family changed for them.
- **Worse:** `Order` is now 225 lines, the largest file, and holds most of what can go wrong. The review's fault was there. Loops will add to it, so part B should settle first what `Order` keeps and what becomes its own class.
- **Merges** are typed by what comes in, not by T1's stamp. So the types differ from today's builder in three known cases; `t2-new-repr.t` lists them.

## Found and not fixed

Beside [stage 1's list](2026-12-31-llvm-builder-stage-1-result.md), in both builders:

- `our $x = "0x10"; print 1 / $x;` prints 0.0625; perl reads 0, and dies.
- `($x .= "b") .= $x` on `"a"` gives `ab`; perl gives `abab`.
- `#!perl -l` is ignored.
- `print $strict::VERSION` prints nothing.

In the new builder: `our $été` is refused as "the special variable", with its name in raw bytes.

## Decisions made on the way

| Decision | What it costs if wrong |
|---|---|
| `lli` killed by a signal is `BROKE`, not `WRONG` | nothing: either makes the tool exit 1 |
| `t2-new-piece.t` deleted with the one method it tested | nothing: `t2-new-sequence.t` covers joining |
| The `<=>` of a NaN writes one constant a line later | nothing |
| No separate `Convert->truth`: `as($node, 'i1')` is that | nothing |
| An `eval` that cannot die is refused too, so `$@` needs no rule of its own | some programs refused |
| Merges typed by their ways, unlike today's builder in three cases | a wrong number where ways join |
| `local` refused for the whole program at once, so that its message names it | nothing |
| A list assignment to package scalars is taken: B::SoN makes it plain stores | nothing: tested |
| A read whose place among the stores is not known is refused | some programs refused: none seen |
| What may stop the program is refused where it would run early, not lowered once in each arm | some programs refused: none of the probes |
| A division that dies too late is left: the graph does not say where it stood | output before a death that perl gives without it |
| The "no place" refusal stays, untested | one untested line |
| "a die that is caught" is now "a die", though a small thing: these names order part B | nothing |

## The choice

1. **Go on to part B**, starting with loops, then arrays and variables kept in memory. A plan first, as before. *Recommended:* the parts stay separate and the results are sound, but settle `Order`'s shape before loops go in.
2. **First make Rhei read further:** change the line in `Choices.pm`, and look at `&of`. Then the count can say something about lowering before more is built.
3. **Stop**, and delete the new files.
