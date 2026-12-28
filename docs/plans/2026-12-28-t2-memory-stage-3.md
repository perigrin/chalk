# T2 Memory, Stage 3: Release Arrays, Hashes, Objects, Cells and Closures

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A container that a compiled program no longer uses is freed, with what it holds. Compiled T2 compiles its own source without Boehm.

**Architecture:** One rule for memory: *a value stored in memory holds a count*. The runtime's stores take one and give up the one they overwrite. One rule for the graph, as in stage 2: *an operand is borrowed, a result is owned*. A value read out of memory takes a count as it is read. `Ownership.pm` applies that to arrays, cells and closures as it does to strings.

**Tech Stack:** LLVM 18 IR text in `lib/Chalk/Target/LLVM/Runtime.pm`; Perl 5.42 classes; `lli-18`.

**Spec:** `docs/specs/2026-12-28-t2-memory-management.md`

## Global Constraints

- No program's output changes. The wire and T1 do not change.
- **A leak is allowed, a wrong free is not.** An op `Ownership.pm` does not name keeps its operands, and its result takes a count that is never given up.
- Cycles leak. A file handle (kinds 12, 13) is not freed: closing one can be seen, so it is stage 4's.
- `Impl.ll` is rebuilt before each commit that touches the runtime or the builder.
- A test is seen failing before its change.

## Decisions this plan makes

- **An address read as a number keeps its value for good.** `refaddr($x)`, a reference printed, or used as a hash key: perl keeps `$x` until its scope ends, so no other value gets that address while `$x` is in scope. T2 gives a value up at its last use, which can be sooner. A second value at the same address would be a silent wrong answer. So the runtime marks such a block as never freed (the spec's rule 4). Stage 4 has scope ends and can do better.
- **Dropping does not recurse.** The last drop of a container puts it on a list of pending blocks; the outermost drop empties the list.
- **`t2_aget`, `t2_hget` and `t2_alias_val` still return a borrowed value.** The op T2 prints takes the count. The runtime's own calls to them stay as they are.
- **A variable on the stack gives up its value at each way out of its function.** One on the heap is a counted block like any other.
- **`Chalk::IR::Analysis::Ownership` starts with its first user.** With every read counted and every parameter borrowed, no fact about another sub is needed in this stage. Stage 4 needs "can a program see this value go" and stage 5 "who lends to whom"; both are the analysis's.

## Review Focus

- `$a = $a->{next}` in a loop: the old value is freed only after the new one has its count.
- `@a = (@a, 1)`, `@a = map {…} @a`, `%h = (%h, …)`: the source is read before it is cleared.
- `shift`, `pop`, `splice`, `delete`: the value moves out, one count.
- An element, or a whole array, overwritten by a callee while the caller holds `$_[0]` or a `foreach` item.
- A chain of a million nodes: dropped without overflowing the stack.

---

### Task 1: What each kind owns

**Files:** Modify `Runtime.pm`. Test: `t/bootstrap/ir/t2-a-count-frees-what-a-container-holds.t`.

**Produces:**
- `void @t2_dup(%Slot)`, `void @t2_drop(%Slot)`: tags 3, 5, 6, 8, 9, 10.
- `void @t2_dup_ptr(i8*)`, `void @t2_drop_ptr(i8*)`: any block, by the kind in its header.
- What the last drop gives up: kind 3 its elements, index and metaobject; 6 its value and metaobject; 7 its cells; 8 its environment; 9 its container and key; 10 its hash, key and old value; 11 its object.
- `void @t2_pin(%Slot)`: never freed. `t2_referent_address` and the text of a reference call it.

- [ ] Test each kind, a shared inner value, a chain of 1,000,000, a pinned one. RED, then GREEN. Commit.

### Task 2: The runtime's stores

**Files:** Modify `Runtime.pm`. Test: the same file.

- [ ] Each store in the runtime (about 55 functions) takes a count and gives up what it overwrites; each that builds a value only to store it gives its own up after. A move (`shift`, `pop`, `splice`) hands its count over.
- [ ] Commit.

### Task 3: The graph

**Files:** Modify `Ownership.pm`, `Node/Memory.pm`, `Printer.pm`. Test: `t/bootstrap/ir/t2-a-container-is-freed-after-its-last-use.t`, in the form of stage 2's: 20 passes and 120, as perl's output, and no more blocks of any kind left.

- [ ] Programs: a list built and read; nested containers; an object with fields; a closure made each pass; a cell written by a callee; `die` through three frames; `sort`, `map`, `grep`, `splice`, `local`. RED, then GREEN.
- [ ] Commit.

### Task 4: The whole

- [ ] The T2 suite with `CHALK_T2_CHECK_HEAP=1`: no failure.
- [ ] The three programs of the spec's table, native, no Boehm: peak memory and run time go in the table.
- [ ] Compiled T2 compiles its own source without Boehm; the output is perl's.
- [ ] A fresh reviewer. Then `pu`'s validation, and the push.
