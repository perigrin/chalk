# T2 memory, stage 5: counts nothing needs

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** T2 takes no count for a value that cannot have one, or that something else holds for as long as it is used.

**Architecture:** `Chalk::IR::Analysis::Ownership` reads T1 and says which calls end nothing their caller holds.
`Chalk::Target::LLVM::Ownership` uses that, and its own table of ops, to leave out counts within a block.

**Spec:** `docs/specs/2026-12-28-t2-memory-management.md`

## Measured first

T2 lowering a 56 KB wire, native, by callgrind (11.2e9 instructions): `malloc` and `free` 22%, finding methods 17%,
`t2_drop` with the frees it makes 12.5%, comparing numbers 12%. There are 22.8 million drops; 9.3 million of them are
two regex functions giving up numbers. So this stage can win a few percent, and stage 6 more.

## The rules

1. **A number takes no count**: a boxed number, arithmetic's result, a merge of only such.
2. **What is read from memory is borrowed** while nothing can end it: every op after the read, up to and with its last
   use, is one that stores nothing, gives nothing up and runs no code of the program; and that last use is in the
   same block. What it was read out of is given up after that use, not before.
3. **A quiet call** counts as such an op. A sub is quiet when each node of its graph that is fixed, or makes a memory
   version, is itself a quiet call, a store into the sub's own `my` or parameter, or a read that may make what it reads. A method call is quiet when every method of that name is.

Rules 2 and 3 stand down for the whole program where an op may run the program's code (a tie, an overloaded operator,
a `%SIG` handler) or where a program can see when a value goes (a `DESTROY`).

## Review Focus

- A borrowed element whose container is overwritten, emptied or shifted before the last use.
- A borrowed value whose owner's last use is before its own.
- A method quiet in one class and not in another of the same name; a recursive quiet sub; one named at run time.
- A quiet sub that dies.

### Task 1: the analysis

- [ ] Failing test `t/bootstrap/ir/analysis-says-which-calls-end-nothing.t`.
- [ ] `Chalk::IR::Analysis::Ownership->run(\%graphs)`, `->quiet($call)`.

### Task 2: T2 leaves the counts out

- [ ] Failing test `t/bootstrap/ir/t2-a-value-read-and-used-at-once-takes-no-count.t`: on the text T2 prints, and what the programs do.
- [ ] `Ownership.pm`; `emit_call` marks a quiet call.

### Task 3: suites with and without the heap check, the numbers, push
