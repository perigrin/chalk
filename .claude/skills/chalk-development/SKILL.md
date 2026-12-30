---
name: chalk-development
description: Work on the Chalk compiler. Covers which part does what now (B::SoN, the Sereal wire, type analysis, T2 and LLVM, the runtime, Chalk's own parser), how to set up and run one case or every gate, the rules that tests enforce, and the traps. Use before you change anything in lib/Chalk, t/ or tools/ of Chalk.
---

# Chalk Development

Chalk compiles a subset of Perl, and is written in that subset. This skill says
what is true of the code now and how to work on it. The rules themselves are in
[CLAUDE.md](../../../CLAUDE.md), and this does not repeat them all.

Use `perl-development:writing-perl-5-42` for the Perl itself, and write the
failing test first.

## What does what

```
Perl source
  -> B::SoN (perl5-son, another repository): perl compiles the source, and B::SoN
     turns the optree into a Sea of Nodes graph, written as a Sereal "wire"
  -> Chalk::IR::Loader            reads the wire into Chalk::IR::Node objects, and the MOP
  -> Chalk::IR::Analysis::Types   finds types ("T1": the Perl graph)
  -> Chalk::Target::LLVM          "T2": a new graph typed in LLVM's types, then printed
  -> lli or clang                 runs it; its output is compared with perl's
```

| Part | Where |
|---|---|
| T2's builder, split by concern | `lib/Chalk/Target/LLVM/Builder.pm`, `Builder/{Args,Calls,Containers,Control,Regex,Shape,Values,Variables}.pm` |
| Runtime T2 links in | `lib/Chalk/Target/LLVM/Runtime.pm`, and `lib/Chalk/Impl/*.pm` compiled into `Runtime/Impl.ll` |
| When memory is freed | `lib/Chalk/IR/Analysis/Ownership.pm`, `lib/Chalk/Target/LLVM/Ownership.pm` |
| Chalk's own front end | `lib/Chalk/Bootstrap/` (Earley parser, five semirings) |
| `Test::More` that Chalk can compile | `t/lib/Test/Chalk.pm` |

**Chalk has two front ends.** B::SoN feeds T2 today. Chalk's own parser is to
replace it, so nothing after the loader may ask who made the graph.

There is no `Parser.pm`, `IR/Builder.pm`, `Interpreter.pm`, `grammar/chalk.bnf`,
`./prove`, C target or XS target. Text that names them describes an older Chalk.

## Read first

1. `docs/specs/`, newest first. A spec marks each point **[decided]** (perigrin's)
   or **[proposal]** (open to correction). Do not reopen a decided one.
2. `docs/plans/` for the area you will change. See "Plan Discipline" in CLAUDE.md.
3. The two `# ABOUTME:` lines at the top of a file, before the file.
   `grep -rh ABOUTME lib/Chalk/Target` is a map.

The type work follows a paper that is not public. Do not copy its text here.

## Set up

- perl 5.44.0. The code says `use 5.42.0`.
- LLVM 17 or later. Tests run `$LLI`, or `/usr/bin/lli`.
- A checkout of perl5-son, built with `perl Makefile.PL && make`. It needs
  `Sereal::Encoder`.

```bash
export PERL5_SON_LIB=/path/to/perl5-son/lib             # default: ~/dev/perl5-son/lib
export PERL5LIB=/path/to/perl5-son/blib/arch:$PERL5LIB  # its compiled half
export LLI=/path/to/lli                                 # if it is not /usr/bin/lli
```

On macOS, also set `SON_XS=/path/to/perl5-son/blib/arch`: the harness looks for
`SoN.so`, and the file there is `SoN.bundle`. Wires and lowering work there, but on
arm64 with LLVM 23 the compiled programs printed nothing. Run the tests on Linux.

## Run things

| To | Run |
|---|---|
| run one test | `perl -Ilib -It/lib t/bootstrap/ir/NAME.t` |
| run one corpus case | `perl script/t2-case c001` (or `file:N`) |
| make a wire by hand | `perl -I$PERL5_SON_LIB -MO=-q,SoN,sereal,not_package=SoN x.pl > x.wire` |
| see every reason T2 refuses it | `perl -Ilib -It/lib tools/t2-refusals.pl x.wire` |
| check Chalk's own tests, compiled by Chalk | `perl -Ilib -It/lib tools/self-host.pl` |
| find what blocks the most of them | `perl -Ilib -It/lib tools/self-host.pl --next 10` |
| run every gate | `tools/gates.sh --out DIR --jobs N` |
| rebuild the runtime after a change in `Chalk::Impl` | `perl -Ilib tools/build-impl-runtime.pl` |

`t2-case` answers SAME, DIFFERS, REFUSED, or DEVIATES (a difference declared in
`t/data/census-deviations.tsv`).

## The rules that matter most

1. **perl is the only judge.** Compare with what perl 5.44 prints, never with what
   Chalk printed before.
2. **Refuse; never guess.** What T2 cannot lower correctly, it refuses by name:
   `out('why')` in the builder, which reaches the user as `GAP: ...`. A wrong
   answer is the worst result there is. A refusal is work to do.
3. **A type may be too wide, never too narrow.** Too wide costs speed. Too narrow is
   a wrong answer. A rule that must choose takes the wider.
4. **T1 is never changed by T2.** T2 builds its own graph. A conversion between
   representations is a node of its own.
5. **A representation is chosen once,** in the builder. The printer decides nothing.
6. **The same input gives the same bytes.** Sort every hash you walk.

Tests enforce these, so they fail if you forget:

| Rule for `lib/` | Test in `t/bootstrap/` |
|---|---|
| no module from outside Chalk, core ones included | `lib-loads-no-outside-modules.t` |
| every module is a class | `style-every-module-is-a-class.t` |
| no `require` | `lib-requires-nothing.t` |
| no `tie` | `no-tie-in-the-subset.t` |
| the emitted IR names no target | `llvm-ir-names-no-target.t` |
| `Impl.ll` is built from the present source | `impl-runtime-is-built-and-current.t` |

No test checks that every sub has a signature. Write one all the same.

## Traps

- **"B::SoN produced no graph"** usually means that perl could not load B::SoN, not
  that your program is at fault. The harness hides the message. Make the wire by hand
  to see it. A missing `Sereal::Encoder` and a missing `blib/arch` both look like this.
- **A test that is REFUSED has not passed.** Look at the verdict, not only at the exit
  code of what you ran.
- **`lib/` is itself a program Chalk compiles.** Perl that T2 refuses is a problem in
  `lib/` even when perl runs it well. Run `tools/self-host.pl` after a change there.
- **`lower_program` stops at the first refusal.** Use `tools/t2-refusals.pl` for all of
  them, or you will fix one and find the next.
- **Memory is a tested behaviour.** `DESTROY` runs when perl would run it, and a file
  handle closes when its last holder goes. Read
  `docs/specs/2026-12-28-t2-memory-management.md` before you move a use of a value.
  Cycles leak for now, by decision.
- **A baseline is not updated to make a failure pass.** `--update` records a gain that
  you have looked at.
- **The `Bootstrap` in a path is history.** It is not a separate project.

## Before you say that it is done

1. The new test failed before the change, and passes now.
2. The `t/bootstrap/ir` tests for what you touched pass.
3. `tools/self-host.pl` and `tools/audit-probes.pl` lose nothing.
4. You said which cases are still refused, by name.

When something here is wrong, correct this file in the same commit as the change
that made it wrong.
