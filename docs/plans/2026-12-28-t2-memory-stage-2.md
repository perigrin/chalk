# T2 Memory, Stage 2: Release Strings and Temporaries

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A string that a compiled program made and no longer uses is freed.

**Architecture:** A pass over T2's own graph, `Chalk::Target::LLVM::Ownership`, runs when a function is built and before it is printed. It finds each string the function owns, its last use on every path, and adds a `Drop` there. Where something keeps the string it adds a `Dup`. The runtime's `t2_dup` and `t2_drop` change the count that stage 1 put in the header.

**Tech Stack:** LLVM 18 IR text in `lib/Chalk/Target/LLVM/Runtime.pm`; Perl 5.42 classes; `lli-18`.

**Spec:** `docs/specs/2026-12-28-t2-memory-management.md`

## What is there today

- In T2 a `my` scalar that nothing refers to is not in memory: it is a value in the graph. So "temporaries" covers most `my` scalars that hold strings.
- A string has two blocks: its bytes (kind 1), and a box (kind 2) where it is a `%Slot`. Copying a `%Slot` shares the box.
- `t2_slot_str` hands back the box's own bytes for a string, and new bytes for a number. Its caller cannot tell which.

## Global Constraints

- **Only kinds 1 and 2 are freed.** Arrays, hashes, cells and closures keep what is stored in them until stage 3.
- No program's output changes. The wire and T1 do not change.
- **A leak is allowed, a wrong free is not.** An op the pass has no contract for keeps its operands (they get a count that is never given up), and its result is never freed. The pass names those ops on request.
- A block whose count has its top bit set (a constant) never changes; it is in read-only memory, so the count is read before it is written.
- `Impl.ll` is rebuilt before each commit that touches the runtime or the builder.
- A test is seen failing before its change.

## Decisions this plan makes

- **The convention:** an operand is borrowed for the call; a result is owned by the caller. This is the spec's table, for strings.
- **A sub's parameters are borrowed and its result is owned.** `return $x` of a parameter takes a count. So no analysis across subs is needed in this stage, and `Chalk::IR::Analysis::Ownership` starts in stage 3, which is its first user.
- **Contracts are per LLVM op, in one table in `Ownership.pm`:** `owned` (a new string), `alias` (may be one of its operands: it takes a count at once), or none. `borrows` lists the ops that only read their operands. These are facts about T2's runtime, not about perl, so they are not in `BuiltinTable`.
- **`t2_slot_str` keeps its meaning inside the runtime.** The conversion that T2 prints calls a new `t2_slot_str_own`, which takes a count where the bytes are the box's. The runtime's other callers are not touched by that.
- **A merge (Phi) is owned if any way into it is.** A way that brings a borrowed value takes a count at the end of its block.
- **A value that is live on one way out of a branch and not on the other is dropped at the start of the other.** Where that block has other ways in, a new block is put on the edge.

## Review Focus

- `$s .= "x"` in a loop: the old string is freed on each pass, the last one is not. (Task 3)
- A call that dies between a string's making and its last use: freed on the way out, once. (Task 3)
- The same value given twice to one op, or on two ways into one merge: one count each. (Task 3)
- A string constant, `""`, and a number's string (`"Inf"`) on a way into a merge: never written to. (Task 1)
- `return $x` where `$x` is the caller's own variable, then that variable is used again. (Task 4)

---

### Task 0: `Chalk::IR::Analysis` is a parent class

Its content moves unchanged to `Chalk::IR::Analysis::Types`. Test: `t/bootstrap/ir/an-analysis-defines-run.t`.

### Task 1: Counts and freeing in the runtime

**Files:** Modify `lib/Chalk/Target/LLVM/Runtime.pm`. Test: `t/bootstrap/ir/t2-a-count-frees-its-string.t`.

**Interfaces — Produces:**
- `void @t2_dup_str(%Str)`, `void @t2_drop_str(%Str)`: the bytes' count. A null pointer: nothing.
- `void @t2_dup(%Slot)`, `void @t2_drop(%Slot)`: tag 3 only; the last drop of a box drops its bytes, then frees the box.
- `%Str @t2_slot_str_own(%Slot)`.
- `void @t2_free(i8*)`: `free` of the block. In checking mode it overwrites the contents with `0xDD`, sets the kind to 0, and keeps the block, so `t2_check` stops the program at the next value made from it. The heap report counts it as gone.

- [ ] Write the test: a small `.ll` that includes `Runtime->prelude` and calls the functions. Assert: two `t2_dup`, three `t2_drop` free once; a constant is unchanged; `t2_drop_str` of null does nothing; a use after the last drop stops with `T2: heap check:`.
- [ ] See it fail. Write the functions. See it pass.
- [ ] Commit.

### Task 2: The pass, on straight-line code

**Files:** Create `lib/Chalk/Target/LLVM/Ownership.pm`. Modify `Node/Memory.pm` (`Dup`, `Drop`), `Lower.pm` (runs it on each function), `Printer.pm` (`%Slot>%Str` prints `t2_slot_str_own`). Test: `t/bootstrap/ir/t2-a-string-is-freed-after-its-last-use.t`.

**Interfaces — Produces:** `Chalk::Target::LLVM::Ownership->new( blocks => \@blocks )->place`, which changes the blocks in place; `->unknown` returns `{ op => count }` of the ops with no contract that were given a string.

- [ ] Write the test. Each program runs with the heap check and the report. Assert the output is perl's, and that 100 more passes make no more strings.
- [ ] See it fail. Write the pass for one block. See it pass. Commit.

### Task 3: Branches, loops, merges, dying

**Files:** Modify `Ownership.pm`. Test: the same file.

- [ ] Add the programs of Review Focus 1, 2 and 3. See each fail (a string left per pass). Add liveness over blocks, the merge rule and the edge blocks. See them pass. Commit.

### Task 4: Subs

- [ ] Add programs for `return` of a parameter, of a new string, of an element, and for a method and a closure. See them fail. A `retval` takes a count or hands its own over. See them pass. Commit.

### Task 5: The runtime's own temporaries

The ops with an `owned` contract also make strings inside themselves (`t2_concat_s` makes two from two numbers).

- [ ] For each: a loop over the op with numbers, characters past 0xFF, and strings as operands. Assert no strings are left. Fix those that fail. Commit.

### Task 6: Validation

- [ ] The whole T2 suite in checking mode.
- [ ] The three measured programs: peak memory and run time, in the spec's table. More than 25% worse than stage 1: stop and ask.
- [ ] One review by a fresh reviewer. Push wip. The pu checks. Push pu.
