# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is the mainline Chalk worktree. Chalk is a self-hosted optimizing compiler for Perl, written in Perl. It began as a clean-room reimplementation ("Chalk::Bootstrap") undertaken to resolve architectural constraints in an earlier implementation; that reimplementation has since replaced the earlier version and is now the only Chalk. Many code paths still carry the `Bootstrap` name (`lib/Chalk/Bootstrap/`, `t/bootstrap/`, `docs/chalk-bootstrap.bnf`) — those are historical and do not indicate a separate project.

**Goal**: A self-hosted optimizing compiler for Perl. Chalk parses a restricted Perl subset into a Sea-of-Nodes IR and lowers it to Perl, XS/C, and (planned) LLVM IR backends. The BNF-meta-grammar self-hosting validation gate (generating a recognizer equivalent to the hand-written version) has been passed; self-hosted compilation of the full Perl subset is ongoing.

**Origin doc**: The original clean-room PRD lives at https://gist.githubusercontent.com/perigrin/eb2b536c312b6fee3584bb0f7d97cde0/raw/af1e52bd340ce7b588a6c2fca4b0de141c74f8f9/cleanroom.md — useful as history, not as current spec.

**Design Philosophy**: Correctness > Simplicity. See `ARCHITECTURE.md` Design Principles for the current principle set (immutability, determinism, progressive filtering, correctness over performance).

**Architecture**: Read [ARCHITECTURE.md](ARCHITECTURE.md) for the layered
parsing pipeline design. Read [CONTRIBUTING.md](CONTRIBUTING.md) for where
different types of fixes belong.

## Development Environment

**Perl Version**: This project runs on Perl 5.44.0 (owner, 2026-12-06); code still declares `use 5.42.0` for `feature class` support.

**CRITICAL**: Always use these skills when working on this project:

1. **writing-perl-5.42.0** - For all Perl code
   ```
   /skill writing-perl-5.42.0
   ```
   Ensures proper use of modern Perl 5.42.0 features including `feature class`, auto-exported builtins, and correct idioms.

2. **test-driven-development** - For all new code implementation
   ```
   /skill test-driven-development
   ```
   Enforces TDD workflow: write failing test → implement → verify pass. This is a strict requirement per the implementation plan.

**Run tests**:
```bash
perl -Ilib t/bootstrap/file.t          # Single test
perl -Ilib t/bootstrap/*.t             # All bootstrap tests
```

**Code Style**: Modern Perl 5.42.0 with:
- `use 5.42.0; use utf8;` at the top of all files
- `feature class` for OO (requires `no warnings 'experimental::class';`)
- Postfix dereferencing (`$ref->@*` not `@$ref`)
- `true`/`false` builtins (not 1/0)
- Signatures for subs/methods
- ABOUTME comments: All code files start with 2-line `# ABOUTME:` comments explaining file purpose

## Architecture

### Three-Layer Compilation Pipeline

1. **Parser Layer** (Phase 1a): Scanless Earley parser with Boolean semiring
   - Recognize grammar using Predict/Scan/Complete algorithm
   - Terminal matching with regex patterns anchored at `\G`
   - Progressive testing: unambiguous → ambiguous → full grammar

2. **IR Layer** (Phases 2a-2b): Sea of Nodes intermediate representation
   - Hash-consed immutable graph nodes (4 types: Start, Return, Constant, Constructor)
   - Use-def chains for optimization passes
   - Semantic actions thread through comonad Context (extract/extend/duplicate operations)

3. **Code Generation Layer** (Phase 3): Emit Perl code
   - Deterministic output (byte-identical across runs)
   - Target abstraction supports multiple backends
   - Generates `feature class` recognizers

### Comonad-Based Context Threading

The `Chalk::Bootstrap::Context` implements a comonad interface to thread evaluation context functionally:

- **extract**: Get current focus value (IR node)
- **extend**: Apply semantic action to children, aggregate results
- **duplicate**: Create nested contexts for alternatives

This enables semantic actions to compose without mutation. See `docs/comonad-specification.md` for details.

### Sea of Nodes IR

Graph-based IR with explicit data-flow:

- **Hash consing**: Identical nodes share single object (key = operation + input IDs)
- **Immutable**: Nodes never mutated after construction
- **Use-def chains**: Bidirectional producer/consumer tracking
- **4 node types**: Start (entry), Return (exit), Constant (literals), Constructor (grammar construction — parameterized by class: Symbol, Expression, Rule)

See `docs/ir-node-types.md` for complete taxonomy.

### BNF Meta-Grammar

10-rule self-hosting grammar (see `docs/bootstrap-meta-grammar.md`):
- Grammar, Rule, Alternatives, Sequence, Element, Atom, Quantifier, Comment, Identifier, InlineRegex
- Quantifiers (`*`, `+`, `?`) desugar to helper rules during compilation
- Whitespace/comments: `/(?:\s|#[^\n]*)*/` pattern throughout

## Testing Strategy

**Progressive Layer Testing** (per Chalk architecture patterns):

1. **Layer 1**: Boolean semiring only (recognition)
   - Test: Unambiguous grammars accept/reject correctly
   - Files: `t/bootstrap/earley-boolean.t`

2. **Layer 2**: Boolean + Semantic semiring (IR construction)
   - Test: Parse produces expected IR nodes
   - Files: `t/bootstrap/semantic-ir.t`, `t/bootstrap/comonad-threading.t`

3. **Layer 3**: Full pipeline with codegen
   - Test: Generated code structure + determinism
   - Files: `t/bootstrap/codegen-*.t`

4. **Integration**: Self-hosting validation
   - Test: Generated recognizer ≡ hand-written recognizer
   - File: `t/bootstrap/bootstrap-validation.t` (currently TODO until Phase 3)

**All tests must pass 100%** - no TODO tests on critical path after their phase is complete.

## Development Workflow

Implementation follows a **build-then-review** pattern. Reviews happen after
every issue (milestone task), not just after phases. Use the `paad:agentic-review`
skill for automated multi-agent review.

### Step 1: Implementation

Follow TDD (test-driven-development skill). Write failing test, implement
minimal code to pass, refactor, commit. Use the required skills
(`writing-perl-5.42.0`, `test-driven-development`). Commit frequently.

**Bilateral coverage rule for precedence levels:** When adding spec tests
for a new precedence level (or any new comparable numeric ranking among
operators), the test must cover at least one operator on EACH side of the
new level — one that is tighter and one that is looser. A test that checks
only one direction can pass even when the new level is grossly misnumbered,
because the wrong number is still numerically defined and compares correctly
in one direction. See `docs/plans/2026-05-11-step2-second-blocker.md` for
the case study where this rule would have caught a 2-attempt rollback cycle.

**Nested-context coverage extension:** when the feature affects how rules
combine in chains (e.g., a list-op-after-list-op), the bilateral coverage
must also include multi-level invocations. Test `f X`, then `f g X`, then
`f { ... } g X`. A flat-only test set can pass while chained contexts
break — a single-level rule that assigns a marker may interact incorrectly
with the same rule firing again at the next level. See
`docs/plans/2026-05-12-list-operators-as-predeclared.md` for the case
study where this rule would have caught a 1-attempt rollback cycle.

**Precedence semiring scope rule:** precedence levels in the Precedence
semiring describe operator binding-priority — "X binds tighter than Y."
They are NOT for parser-state markers, symbol-table info, or
parser-greediness rules. Heuristic: if implementing a "precedence rule"
needs more than ~5 special-case sites in the semiring (multiple
`_complete_prec` exemptions, multiple `_scan_multiply` rejections, marker
"propagation" through unrelated rules), the rule is probably not
precedence. It's likely either grammar (add a rule) or a different
parser/semantic layer (fixup walker, symbol table, TypeInference). See
`docs/plans/2026-05-12-list-operators-as-predeclared.md` Lesson 1.

### Step 2: Review (after every issue completes)

Run `/paad:agentic-review` after completing each milestone issue. This dispatches
specialist agents (Logic, Error Handling, Contract, Concurrency, Security) in
parallel, verifies findings, and produces a report in `paad/code-reviews/`.

Do NOT proceed to the next issue until review findings are addressed.

**Why per-issue**: Reviewing after each issue catches problems before they
compound. A bug in Issue #2 (DFA construction) that isn't caught until Issue #5
(completion refactoring) is much harder to fix. The earlier review found the
DFA terminal_map built-but-never-consumed gap at Milestone 12 — per-issue
review would have caught it at the issue where it was built.

### Step 3: Address Findings

Fix Critical and Important issues before proceeding. Suggestions can be
deferred. Use the `receiving-code-review` skill for guided implementation
of review feedback.

### Step 4: Simplify

After addressing review findings and committing fixes, run `/simplify` to
review all changed code for reuse opportunities, quality issues, and
efficiency problems. This catches redundant state, copy-paste divergence,
stringly-typed patterns, and dead code introduced during the fix cycle.

## Code Review Standards

Reviews (whether via `paad:agentic-review` or ad-hoc) MUST verify:

1. **Test coverage** — all implemented methods have tests, tests use real
   grammars (not just toy examples), integration tests exist
2. **Missing artifacts** — required data files, grammar specs, config files
3. **Test reality** — tests parse real input, generate real output, validate
   against actual grammar specifications

**Why**: We reached 299 passing tests across Phases 0-2b but never tested
parsing the actual BNF meta-grammar — all tests used inline toy grammars.
Reviews must verify tests are comprehensive and realistic, not just passing.

## Implementation Phases

### Perl Parsing Roadmap

See **`docs/chalk-parse-perl-plan.md`** for the detailed 9-phase roadmap:

- **Phase 0**: Wire 65-rule Perl grammar through existing BNF pipeline
- **Phases 1-5**: Progressive grammar recognition with synthetic tests,
  adding Precedence/Type/Structural semirings and Aycock optimizations as needed
- **Phase 6**: Perl IR from parsed source (file-driven, least to most complex)
- **Phase 7**: Lower to Perl (validate against existing source)
- **Phase 8**: Lower to XS (validate functional equivalence)
- **Phase 9**: Optimizations (Peephole, GCM, Aycock)

## Critical Design Constraints

1. **Strict TDD**: Write failing tests before implementation code (use test-driven-development skill)
2. **Immutability**: All Context operations return new contexts (no mutation)
3. **Determinism**: Code generation must produce byte-identical output across runs
   - Sort all hash iteration
   - Stable helper-rule naming (derive from source position)
   - Content-based node IDs (not creation order)
4. **Progressive Testing**: Test each layer independently before integration
5. **No outside modules in lib/**: lib/ loads only Chalk's own modules and
   pragmas that compile to nothing at run time -- `use VERSION` (its builtin
   bundle: `blessed`, `refaddr`, `trim`, ...), `strict`, `warnings`, `utf8`,
   `feature`, `experimental`, `constant`, `integer`. No CPAN, and no core
   modules either (Scalar::Util, List::Util, Carp, Exporter, parent,
   Math::BigInt, ...): whatever lib/ loads, chalk must compile when it
   compiles itself, and every module is one more thing on that path. Need
   what a module gives? Use a builtin, or write the few lines in Chalk. Tests
   and tools/ may use core modules; lib/ may not.
   - **One exception, temporary:** JSON::PP, for the loader to read B::SoN's
     JSON wire. It goes when the wire moves to Sereal and
     `Chalk::Loader::Sereal` reads it.
   - t/bootstrap/lib-loads-no-outside-modules.t enforces this; its list of
     modules still under review only shrinks.
6. **All classes, no packages**: every module in lib/ is a `class` (Perl's
   `feature 'class'`): state in fields, behaviour in methods, inheritance by
   `:isa`. No `package` blocks, no subs called on a class name, no `@ISA`
   or `use parent`. A pass that takes options is an object that holds them
   (`Chalk::Target::LLVM->new->lower($program)`), not a class method handed a
   hash.
7. **The runtime is part of the IR graph**: chalk's runtime (the container
   metaobjects `Chalk::MOP::Signals`, `Chalk::MOP::Includes`, the stash
   class, the helpers in Target/LLVM/Runtime.pm) is graphs in the same
   `Chalk::MOP` as the program, not a library linked beside it. Lowering is
   one reachability walk from `main::__PROGRAM__`: what it reaches is
   compiled -- program, module or runtime alike -- and what it does not
   reach is not in the output (no `%SIG` touched, no `Signals`). Only true
   primitives (a system call, an allocation, an `i128` multiply) stay outside
   the graph, as leaf nodes. Hand-written runtime text shrinks toward them.
   - **The leaves are libc** (and LLVM intrinsics): chalk links the C
     library and calls it for what perl itself takes from it -- number
     formatting and parsing (`snprintf`, `strtod`, so output matches perl's),
     `qsort`, `localtime_r`/`strftime`, `setjmp`/`longjmp`, the allocator, and
     the OS (`write`, `opendir`, `getenv`, ...). No raw system calls. Only
     entry points every target's libc has: not glibc-only names such as
     `__errno_location` (macOS spells it `__error`).
   - **Output is statically linked** (perigrin, 2026-11-18): no shared
     libraries at run time, no `dlopen`. XS will be handled another way, not
     by loading native objects. Cosmopolitan libc (one binary for Linux,
     macOS, Windows, the BSDs) is the first candidate to try.
8. **Signatures, not @_**: every sub and method in lib/ declares its
   parameters in a signature (`method lower($program)`, `sub inc_key ($name)`).
   No `my ($x, @y) = @_;`, no `shift`, no reading `@_` at all. The class
   conversion (constraint 6) brings T2's Builder subs, which still unpack
   `@_`, in line.

## Key Files

**Documentation**:
- `docs/bootstrap-meta-grammar.md` - 10-rule BNF specification
- `docs/comonad-specification.md` - Context comonad semantics with examples
- `docs/ir-node-types.md` - Sea of Nodes IR taxonomy

**Data Model**:
- `lib/Chalk/Grammar/Symbol.pm` - Immutable symbol (type/value/quantifier)
- `lib/Chalk/Grammar/Rule.pm` - Immutable rule (name/alternatives)

**Tests**:
- `t/bootstrap/grammar-data-model.t` - Data model tests (24 passing)
- `t/bootstrap/bootstrap-validation.t` - Self-hosting integration test (TODO)

## Validation Gates

### Perl Parsing Gate

Progressive validation targets per `docs/chalk-parse-perl-plan.md`:

- **Phase 5**: All 31 `.pm` files recognized by Perl grammar, producing a unambiguous valid parse tree
- **Phase 7**: Generated Perl matches existing source
- **Phase 8**: Generated XS functionally equivalent to Perl

## Relationship to Main Chalk

This is an **independent clean-room implementation** in an isolated worktree:

- **Learn from** Chalk patterns (Earley structure, progressive testing, semiring architecture)
- **Free to diverge** on implementation details (comonad, Sea of Nodes IR, hash consing)
- **After validation passes**: Compare performance/quality, decide on integration strategy

Reference files in main Chalk (read-only):
- `lib/Chalk/Parser.pm` - Existing Earley implementation
- `docs/semiring-architecture.md` - Progressive layer testing patterns
- `docs/MARPA_COMPARISON.md` - Leo optimization background

## Common Pitfalls

1. **Not using required skills**: This project REQUIRES both `writing-perl-5.42.0` and `test-driven-development` skills
2. **Writing code before tests**: Always write the failing test first (TDD), never implementation code first
3. **Missing `use utf8`**: Always include after `use 5.42.0;` (5.42 defaults to ASCII source encoding)
3. **Old-style dereferencing**: Use `$ref->@*` not `@$ref`
4. **Returning 1/0 for booleans**: Use `true`/`false` builtins
5. **Non-deterministic codegen**: Sort all hash keys, use stable naming schemes
6. **Mutation**: Context/IR nodes are immutable - always return new objects
7. **Premature optimization**: Focus on correctness first
8. **DO NOT use multi-class XS compilation**: The `generate_distribution_multi_class` approach
   was explicitly abandoned. Multi-class XS bundles all classes into one .so but `_run_parse`
   still falls back to `eval_pv`, making it no faster than pure Perl. The correct approach is
   **per-class XS compilation** with **semiring intrinsics** to inline hot-path operations
   (e.g., `is_zero()`) and reduce Perl/C bridge crossings. See `xs_bootstrap_approach.md` in
   the memory directory for the full rationale.

## Working with This Codebase

1. **Invoke required skills**: Always start by invoking `writing-perl-5.42.0` and `test-driven-development` skills
2. **Read the architecture docs first**: Especially comonad-specification.md and ir-node-types.md before implementing parser/IR
3. **Follow strict TDD**: Write failing test → implement minimal code → verify pass (use test-driven-development skill)
4. **Test progressively**: Each layer independently before integration
5. **Commit frequently**: After each sub-phase or working feature
6. **Validate determinism**: Run codegen tests multiple times, diff outputs

## Plan Discipline (Chalk-specific)

Before any "next step" discussion, check `docs/plans/` for relevant existing
plans. This project has a documented history of 80-90% migrations that drift
before completion — do not contribute to that pattern.

Specifically:

1. **Check `docs/plans/` first**: before proposing IR, parser, codegen, or
   semiring work, grep the plan files for existing coverage. Quote the
   relevant "Remaining Work" or equivalent sections.
2. **Audit against plan acceptance criteria, not commits**: when asked "is X
   done?", answer against what the plan says needs to happen, not what has
   been committed. The April 4-7 migration was declared "Final" while its own
   plan listed outstanding Remaining Work.
3. **Known stalled migration**: the SoN-IR/MOP migration (plans:
   `docs/plans/2026-04-04-son-ir-polymorphic-migration.md`, superseded by
   `docs/plans/2026-04-21-chalk-mop-migration-plan.md`) is now **roughly
   two-thirds complete** per the 2026-06-10 re-audit
   (`docs/plans/2026-06-10-mop-migration-reaudit.md`) — the April-2026
   "30–40%, 92 dispatch sites, Shim pending" figures are obsolete.
   Shipped: Shim deleted; zero `compat_class` setters and zero
   `->class()` readers in production; cfg side channel deleted (Context
   carries graph/bindings/control_head/mop/factory);
   `_build_method_graph` deleted — SSA with if/else and loop Phis is
   built during parse; `Graph::body_stmts` gone and `Graph::nodes()` is
   bidirectional; per-parse factory; the Perl target emits from MOP +
   scheduler at golden parity; commit c7361f3c's prototype behavior is
   retired.

   Still open (do not call this migration done): the `($sa,$ctx)`
   backchannel survives privately — Target::C's real entry is
   `_generate_c_files($ir,$sa,$ctx)` and its public `generate($mop)` is a
   stub (the same "literal moved, contract didn't" pattern compat_class
   had); `Context::cfg_state()` is a legacy read adapter with codegen +
   22 test-file consumers; `body` arrayrefs are dual-written on
   MethodInfo / ClassInfo / SubInfo *and* MOP::Method / MOP::Sub with 15
   reader sites left; the `compat_class` field is still on Node (17 test
   files); `Actions::Program()` still returns `Chalk::IR::Program`, not
   the MOP; StructPromotion's MOP path is analyze-only (`rewrite_mop`
   unfiled); DCE is `run($graph,$factory)`, not `run($X)→$X`.

   **Highest-leverage single unblock:** migrate Target::C's entry point
   onto the schedule-driven MOP path (the Perl target already proves it)
   — it is the last load-bearing consumer keeping the backchannel,
   `cfg_state()`, the legacy Perl path, and the body dual-write alive.
   Per the LLVM-first decision it parks near-capstone with the C/XS axis
   (chain filed as zhi "MOP migration 1/4..4/4").
   **Structs decision (architecture review, 2026-06-11,
   `docs/plans/2026-06-11-target-ir-architecture-review-resolution.md`):**
   the metadata structs DELETE eventually — the LLVM backend will read
   the MOP directly (its current ClassInfo consumption is a transitional
   bridge; zhi issue "LLVM backend reads the MOP directly" owns the
   rework and blocks the struct deletion in 4/4). Do not build new
   permanent consumers on the Info structs.
4. **Prototype commits are promises**: commits labeled "prototype:", "draft:",
   "stopgap:", or "WIP:" in Chalk's git history must have a follow-up plan
   or issue. Do not treat prototype state as final. When summarizing work
   that includes prototype commits, preserve the prototype status — do not
   use completion-oriented language.
5. **Use `/paad:alignment` before new spec work**: the paad:alignment skill
   exists specifically for auditing plan-vs-code drift. Run it against
   relevant plans before proposing new specs.
