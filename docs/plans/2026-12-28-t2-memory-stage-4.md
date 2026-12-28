# T2 Memory, Stage 4: Release Values When perl Does

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `DESTROY` runs, and a lexical file handle closes, at the point perl 5.44 does it.

**Architecture:** T1 says where a variable stops holding its value: a new effect node, `ScopeDrop`. B::SoN writes it from the list of what each open scope must undo, which `local` uses today. T2 lowers a `ScopeDrop` to a read that does nothing. That read keeps the value alive to that point, and the last-use rule of stages 2 and 3 gives it up straight after. No other counting rule changes.

**Tech Stack:** B::SoN (`lib/SoN/FromOptree.pm`, `son_node.h`, `son_wire.c`), Chalk (`lib/Chalk/IR`, `lib/Chalk/Target/LLVM`), LLVM 18.

**Spec:** `docs/specs/2026-12-28-t2-memory-management.md`

## Global Constraints

- The one change of the wire is the node `ScopeDrop`: inputs `[value]`, on the memory chain, no fields.
- A program where nothing can be seen going has no `ScopeDrop`, and its wire is byte for byte what it was.
- perl 5.44.0 is the reference. A case not handled is refused by name.
- The mechanism is not B::SoN's own: Chalk's front end can write the same node.

## What perl does (each measured on 5.44.0)

| Case | Order |
|---|---|
| two `my` in a block | the last made goes first, before what follows the block |
| a `my` array | its last item goes first |
| a temporary | after its statement, the last made first; not at its last use |
| a condition's temporary | after the whole `if`, where its block has statements of its own |
| items of a `foreach` over temporaries | after the loop, the last first |
| `return $g->n . "r"` | `$g` goes before the caller sees the string |
| a variable assigned again | the old value goes after the new one is in place |
| `die` through two frames | the inner frame's go first, all before the code after the `eval` |
| `DESTROY` that dies | a warning, `(in cleanup)`; `$@` is as it was |
| `DESTROY` that stores `$self` | the object lives on; it is destroyed again later |
| `exit`, and a `die` nothing catches | the open scopes' `my`s, the inner first |
| what is left at the end | each object once; perl gives no order, so the tests use one object |

## Decisions this plan makes

- **What can be seen going.** A program can see it if one of its classes has a `DESTROY` that does something, or if it opens a file handle in a variable. Then every `my` and temporary whose type may hold a reference gets a `ScopeDrop`. One whose type is a number, a string or a boolean gets none.
- **File handles that stay home.** If no class has such a `DESTROY`, and each handle's variable is only read, printed to or closed in its own sub, then only those variables get a `ScopeDrop`. Chalk's own source is such a program.
- **A way out by `die` has its own `ScopeDrop`s** (changed while building: perl's order there is the inner scope's variables, the temporaries, then the `eval`'s own variables, and only T1 knows it).
- **An op that gives up a value may run a `DESTROY`.** A value read before such an op is read before it in T2 too: tests `r ...` hold it for every kind of op.

## Review Focus

- A `DESTROY` that changes a variable the code after it reads: the new value is read.
- An object held by two variables: it goes with the last.
- A temporary made in one arm of a condition.
- `next`, `last` and `return` out of nested blocks.
- An object in a container that is itself given up.

### Task 1: B::SoN writes `ScopeDrop`

**Files:** Create `lib/SoN/IR/Node/ScopeDrop.pm`; modify `son_node.h`, `son_nodes.c`, `son_wire.c`, `lib/SoN/IR/NodeFactory.pm`, `lib/SoN/IR/Node.pm`, `lib/SoN/FromOptree.pm`, `lib/SoN/Verify.pm`, `lib/SoN/AliasProof.pm`, `lib/SoN/PromotedPrivate.pm`, `lib/SoN/Deparse.pm` (spells nothing). Test: `t/a-scope-says-where-it-ends.t`.

- [ ] Failing test: for each row of the table, the `ScopeDrop`s of the wire, in chain order, by the variable they name; none in a program with no `DESTROY`, and that wire unchanged.
- [ ] `{ my => $pad }` entries in `local_saves`; `_restore_locals` places the node.
- [ ] A binding replaced by an assignment: the old value's node after the store.
- [ ] A statement's temporaries at the next statement of the same block.
- [ ] The deparser's round trip and the census are as they were.

### Task 2: Chalk reads it

**Files:** Create `lib/Chalk/IR/Node/ScopeDrop.pm`; modify `NodeFactory.pm`, `Loader.pm`, `Loader/Wire*.pm`, `ReferenceFlow.pm`. Test: `t/bootstrap/ir/a-scope-drop-loads.t`.

- [ ] Failing test: a wire with one loads, its operand and its place on the chain kept.

### Task 3: T2 gives values up there

**Files:** `Builder/Control.pm`, `Ownership.pm`, `Runtime.pm`, `Loader/WireCheck.pm`. Test: `t/bootstrap/ir/t2-destroy-runs-when-perl-runs-it.t`.

- [ ] Failing test: every program of the table, and the Review Focus ones, compared with perl.
- [ ] `t2_end_one` calls the class's `DESTROY` with a count held for the call; the die flag, `$@` and the wanted context are put back after.
- [ ] What is left when the program ends is destroyed once.
- [ ] The loader's refusal goes.

### Task 4: file handles

**Files:** `Runtime.pm` (kinds 12, 13), `Ownership.pm`. Test: `t/bootstrap/ir/t2-a-file-handle-closes-with-its-scope.t`.

- [ ] Failing test: a file written in a block and read after it; a handle given away; one closed by hand; 2,000 handles opened one after another.
- [ ] The last count of a handle flushes and closes it.

Ruling: a handle's variable gets no `ScopeDrop` of its own. T2 writes each `print` to the file at once, so a program
sees no difference between a handle closed at its scope's end and one closed when its variable is next filled or its
sub returns. It costs a file kept open a little longer, never more than one for each variable.

### Task 5: an address read as a number

- [ ] `t2_pin` keeps a value to its scope's end, not for good, where a `ScopeDrop` names it. Where none does, as now.

Ruling: nothing to change. In a program with a `DESTROY`, `ScopeDrop` keeps each value to perl's own time, so no
address is pinned there (`t2_pin_number`). In every other program T2 may free a value sooner than perl, and its
address could come back while the program still compares it: there it stays pinned.

### Task 6: the suites, the numbers, push

- [ ] The size of Chalk's own wire before and after; the three programs; the self-compile.
