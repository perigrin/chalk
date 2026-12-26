# Types as Objects, Stage A: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Today's types become objects, in B::SoN, on the wire and in Chalk, and no compiled result changes.

**Architecture:** Two class trees, `SoN::MOP::Type` and `Chalk::MOP::Type`, whose source is the same but for the prefix. A node's stamp holds the one object for its type. Sereal carries the objects with `FREEZE` and `THAW`. B::SoN's C keeps its fast arithmetic on type numbers and maps each number to its Perl object.

**Tech Stack:** Perl 5.42+ (`feature 'class'`), XS/C in B::SoN, Sereal protocol 5.

**Spec:** `docs/specs/2026-12-26-types-as-objects-design.md`

## Global Constraints

- The two trees are identical except in name.
- `==` compares types: one type is one object.
- The loader does no type work beyond restoring objects.
- Stage A changes no result: every node of the library's wire has the same type as before.
- Chalk's lib loads only Chalk modules and pragmas; classes and signatures only; postfix dereference only.
- Both repositories land together. Nothing goes to `pu` before the full validation is clean.
- A test is seen failing before its fix.

## Decisions this plan makes

- **Only `Type` and `Type::Union` are built now.** `Object`, `Parameterized` and `Intersection` come with stages B and C, which first need them. `Union` is needed now, for today's `Maybe[T]`.
- **Tables keep names.** `BuiltinTable`, operator tables and `Coerce`'s `from_repr`/`to_repr` go on naming types; `named` turns a name into its object where it becomes a stamp.
- **`stamp_is` replaces comparing a stamp with a string.** It is false for a node with no stamp, as `( $n->stamp // '' ) eq 'Int'` is.

## File Structure

| File | Job |
|---|---|
| chalk `lib/Chalk/MOP/Type.pm`, B::SoN `lib/SoN/MOP/Type.pm` | the classes, the lattice, `named`, `is_subtype`, `join`, `meet`, `FREEZE`, `THAW` |
| chalk `t/bootstrap/types-are-the-same-on-both-sides.t` | the two files are one but for the prefix |
| chalk `lib/Chalk/Sereal/Decoder.pm` | restores type objects, refuses any other |
| B::SoN `son_stamp.c` | type number to Perl object, and back |
| B::SoN `lib/SoN/IR/Stamp.pm`, both `lattice-agrees-*.t` | deleted |

## Review Focus

1. A node with no stamp is asked for its type: `stamp_is` is false, it does not die. (Task 3)
2. A wire naming another class in a frozen object: refused by name, nothing loaded. (Task 4)
3. A wire naming a type that does not exist: refused with the name. (Task 4)
4. One type met many times in a document: each time the same object. (Task 4)
5. `SON_PP=1`, B::SoN with no C: the same wire as with C. (Task 5)

---

### Task 0: A clean start

- [ ] **Step 1:** Commit and push to wip the parked T2 and B::SoN fixes, once their suites pass.
- [ ] **Step 2:** Save what stage A is measured against, in the scratchpad: a copy of chalk's `lib`; its wire from the B::SoN of Step 1; and the wires of `t/corpus`. All later wires are made from this copy, since editing chalk's lib changes its own wire.
- [ ] **Step 3:** Record each suite's failures by file, for both repositories.

### Task 1: The type classes, in Chalk

**Files:** Create `lib/Chalk/MOP/Type.pm`; test `t/bootstrap/mop-type.t`

**Interfaces, produced (both trees):**
- `Type->named($name) -> Type`: the one object; takes `Maybe[T]`; dies `Unknown type: $name`
- `$t->name -> Str`, `$t->parent -> Type | undef`
- `$t->is_subtype($of) -> Bool`, `$t->join($other) -> Type`, `$t->meet($other) -> Type`, `$t->maybe -> Type`
- `Type::Union :isa(Type)`: `$u->members -> ArrayRef[Type]`; `T | Undef` is named `Maybe[T]`
- `$t->FREEZE($serializer) -> List`, `Type->THAW($serializer, @fields) -> Type`

- [ ] **Step 1: Write the failing test.** Over every pair of the lattice's 28 names and each legal `Maybe[T]`, the answers are today's:

```perl
for my $l (@names) { for my $r (@names) {
    my ( $L, $R ) = map { Chalk::MOP::Type->named($_) } $l, $r;
    is( $L->is_subtype($R), Chalk::Grammar::Perl::TypeLibrary::is_subtype( $l, $r ), "$l <: $r" );
    is( $L->join($R)->name, Chalk::Grammar::Perl::TypeLibrary::join_types( $l, $r ), "$l join $r" );
    is( $L->meet($R)->name, Chalk::Grammar::Perl::TypeLibrary::meet_types( $l, $r ), "$l meet $r" );
} }
ok( Chalk::MOP::Type->named('Int') == Chalk::MOP::Type->named('Int'), 'one object' );
is( Chalk::MOP::Type->named('Maybe[Int]')->members->@*, 2, 'a Maybe is a union of two' );
like( dies { Chalk::MOP::Type->named('Slot') }, qr/\AUnknown type: Slot/ );
```

- [ ] **Step 2:** Run `prove -Ilib -It/lib t/bootstrap/mop-type.t`. Expected: FAIL, no such module.
- [ ] **Step 3:** Write the classes, from perigrin's prototype with the fixes listed to them on 2026-12-26 (argument order in `type`, `is_subtype`'s direction, stopping at the top).
- [ ] **Step 4:** Run it. Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 2: The same classes in B::SoN

**Files:** Create `lib/SoN/MOP/Type.pm` (B::SoN), `t/mop-type.t` (B::SoN), `t/bootstrap/types-are-the-same-on-both-sides.t` (chalk)

- [ ] **Step 1:** Write chalk's test: B::SoN's file, `s/\bSoN::/Chalk::/gr`, equals chalk's. It skips where B::SoN is not found, as the other such tests do. Run it. Expected: FAIL, no such file.
- [ ] **Step 2:** Make `lib/SoN/MOP/Type.pm` by swapping the prefix. Run it. Expected: PASS. Change one line of one copy: it must FAIL.
- [ ] **Step 3:** `t/mop-type.t` compares with `SoN::IR::Stamp` over the same pairs. Expected: PASS.
- [ ] **Step 4:** Run both `Makefile.PL` and `make`, then commit in both repositories.

### Task 3: Chalk's stamps are objects

**Files:** Modify `lib/Chalk/IR/Node.pm`, `Analysis.pm`, `Loader.pm`, `Loader/Wire*.pm`, `Graph/TypedInvariant.pm`, `Transform/*.pm`, `ReferenceFlow.pm`, `Node/{PostfixDeref,HashLiteral}.pm`, `lib/Chalk/Regex/Graph.pm`, `lib/Chalk/Target/LLVM/**`, `lib/Chalk/Bootstrap/Semiring/TypeInference*.pm`; the 82 test files that give a stamp by name

**Interfaces, produced:**
- `$node->stamp -> Type | undef`; `$node->set_stamp($type)` dies for anything but a `Type` or undef
- `$node->stamp_is(@names) -> Bool`

- [ ] **Step 1:** Test (`t/bootstrap/ir/node-stamp-is-a-type.t`): `set_stamp('Int')` dies; `stamp_is('Int')` after `set_stamp(named('Int'))` is true, `stamp_is('Num')` false; a node with no stamp gives false for any name. Expected: FAIL.
- [ ] **Step 2:** Settle the `representation` alias. It shares the stamp's field and may hold `Slot`, which is no type. List its users, move each to `stamp` or delete it, then delete the alias.
- [ ] **Step 3:** Convert every comparison and every `set_stamp`. The loader calls `named` on the wire's name for now; Task 6 deletes that.
- [ ] **Step 4:** Run Task 3's test and every Chalk suite. Expected: only Task 0's failures.
- [ ] **Step 5:** Compile the saved wire's subs with T2 before and after: the same LLVM text, byte for byte.
- [ ] **Step 6:** Commit.

### Task 4: Chalk's decoder restores type objects

**Files:** Modify `lib/Chalk/Sereal/Decoder.pm`; test `t/bootstrap/sereal-decoder-types.t`

- [ ] **Step 1:** Write the tests, encoding with the real `Sereal::Encoder` (`freeze_callbacks => 1`, protocol 5):

```perl
ok( $d->[0] == $INT && $d->[1] == $INT, 'one type twice is one object' );
ok( $d->[2] == $MAYBE_INT, 'a union, its parts restored first' );
like( dies { decode($other_class) },  qr/an object of class Foo, which is no type/ );
like( dies { decode($no_such_type) }, qr/Unknown type: Bogus/ );
```

Expected: FAIL, the tag `OBJECT_FREEZE` is no part of the wire.
- [ ] **Step 2:** Decode `OBJECT_FREEZE` and `OBJECTV_FREEZE`, and the back references Sereal writes to a type already met (the track bit marks its target). Take the class only when it is `SoN::` or `Chalk::` followed by `MOP::Type` or `MOP::Type::Union`; call `THAW` on the `Chalk::` one.
- [ ] **Step 3:** Run them and the decoder's existing tests. Expected: PASS, and a back reference to anything but a type is still refused.
- [ ] **Step 4:** Commit.

### Task 5: B::SoN's stamps are the new objects

**Files:** Modify `son_stamp.c`, `son_node.h`, `lib/SoN/IR/{NodeFactory,Value}.pm`, `lib/SoN/FromOptree.pm`, `lib/SoN/FromOptree/StackSim.pm`, `lib/B/SoN.pm`, `lib/B/SoN/TypeLibrary.pm`, `lib/SoN/{Compare,Render/Text}.pm`; delete `lib/SoN/IR/Stamp.pm`; the 53 test files that use it

- [ ] **Step 1:** Test (`t/xs-types.t`): for every pair, C's `is_subtype`, `join` and `meet` give the very object the Perl gives. Expected: FAIL.
- [ ] **Step 2:** `son_stamp_sv(int) -> SV *` returns the object `named` gives, cached; `son_stamp_type(SV *) -> int` finds a number by the object's address and croaks `not a type` otherwise.
- [ ] **Step 3:** Replace `SoN::IR::Stamp->new(type => X)` with `SoN::MOP::Type->named(X)`, and `->type` with `->name`. The wire still writes `->name`.
- [ ] **Step 4:** `make`, then the whole B::SoN suite. Expected: only Task 0's failures.
- [ ] **Step 5:** Task 0's wires, made again with C and with `SON_PP=1`: byte for byte the same.
- [ ] **Step 6:** Commit.

### Task 6: The wire carries the objects

**Files:** B::SoN: `son_wire.c`, `lib/SoN/Serialize/Sereal.pm`, `lib/SoN/{Deparse,Verify,Promote,PromotedPrivate}.pm`, `tools/wire-braun-proof.pl`, the test files that read a wire. Chalk: `lib/Chalk/IR/Loader.pm`, `Loader/Wire*.pm`, `lib/Chalk/Regex/Graph.pm`, `script/chalk-emit-son`, `t/lib/Chalk/CodeGen/Harness/RunUnderPerl.pm`

- [ ] **Step 1:** Test (`t/wire-types-are-objects.t`, B::SoN): a small program's nodes have `$n->{stamp} isa SoN::MOP::Type`, and two nodes of one type share it. Expected: FAIL.
- [ ] **Step 2:** Write the object where the name was, in C and in Perl. Encoders set `freeze_callbacks => 1`.
- [ ] **Step 3:** The loader passes the object to the node; delete its `named` call. `to_wire` writes the object.
- [ ] **Step 4:** Readers of a decoded wire load the type classes and ask `->name`. In B::SoN 844 test and tool files use `Sereal::Decoder` and 84 test files read a stamp: change them by script, and read the diff.
- [ ] **Step 5:** Compare Task 0's wires with new ones, node by node, by type name. Expected: no difference in 232,343 nodes, nor in the corpus.
- [ ] **Step 6:** Time the library's decode before and after, and report both.
- [ ] **Step 7:** Both suites, then commit in both repositories.

### Task 7: One lattice

**Files:** Modify `lib/Chalk/Grammar/Perl/TypeLibrary.pm`; delete `t/bootstrap/lattice-agrees-with-b-son.t` (chalk) and `t/lattice-agrees-with-chalk.t` (B::SoN)

- [ ] **Step 1:** Delete `%PARENT`, `is_subtype`, `join_types`, `meet_types`, `maybe_type`, `is_lattice_type` and what only they use from `TypeLibrary`; callers ask the type. The comment saying why each type sits where it does moves to the type classes, in both trees.
- [ ] **Step 2:** `t/bootstrap/mop-type.t` and B::SoN's `t/mop-type.t` compare with a table of expected answers in the test, saved from Task 1, since the old code is gone.
- [ ] **Step 3:** Both suites. Expected: only Task 0's failures. Commit.

### Task 8: Validation

- [ ] **Step 1:** B::SoN compiles chalk's current lib with 0 subs refused, and T2's refusals are no more than Task 0's.
- [ ] **Step 2:** Census, corpus gate, deparse, `tools/self-host.pl`, `wire-verify.t`, and the audit probes once.
- [ ] **Step 3:** Push both to wip. Report the count of `Unknown`, which stage A leaves at 58,117. Pushing to `pu` waits for perigrin.
