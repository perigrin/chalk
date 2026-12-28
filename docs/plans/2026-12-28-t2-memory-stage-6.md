# T2 memory, stage 6: released memory used again

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** a block whose last count went is handed to the next allocation of its size, without the C library.

**Architecture:** the runtime keeps one list of freed blocks for each size, 16 bytes apart, up to 512 bytes. `t2_free`
puts a block on the front of its list; `t2_alloc` takes the front one. Larger blocks are the C library's, as now.

**Spec:** `docs/specs/2026-12-28-t2-memory-management.md`

## Measured first

`malloc` and `free` are 22% of the instructions of native T2 lowering a 56 KB wire.

## Rulings

- Perceus finds at compile time which freed block an allocation will take. Here the run time does: the list's front is
  that block whenever one of the size went last. It costs a load and a store more, and needs no analysis.
- New small blocks are cut from slabs of 65,520 bytes. The first try took each from `malloc` and asked
  `malloc_usable_size` when it was freed: the answer can be 16 bytes more than was asked for, so a block went on
  another size's list than the one it came from.
- A block's size is in its header, in the last byte of the mark (bits 40-47). `0xA1` there, as before, says it is the
  C library's.
- A list is never given back to the C library. It cannot grow past the most blocks of its size ever in use at once.
- A checking program puts nothing on a list, so a freed block used again is still found. Tests of what reuse can break
  run without the check.

## Review Focus

- A value read after its block was handed on: the whole T2 suite runs both with and without the heap check.
- A block made longer: it moves to a block of its new size, its count kept.
- A block waiting to be ended holds a link where its header was: its size must come through that.
- Peak memory where a program frees many blocks of one size and then wants another.

### Task 1

- [x] Failing test `t/bootstrap/ir/t2-a-freed-block-is-handed-to-the-next.t`: 40 blocks of 200 bytes freed and made again are the same ones, the last freed first; one of another size is not; a big one is freed.
- [x] `t2_alloc`, `t2_free`, `t2_realloc`, `t2_end`, `t2_ends_run`, `checked`.

### Task 2: both suites, the numbers, push
