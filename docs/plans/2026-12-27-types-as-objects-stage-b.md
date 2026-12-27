# Types as Objects, Stage B: Object Types and Method Calls

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** An object's type says its class (`Object[Foo]`), and a method call has the type of what it can return.

**Architecture:** `Type::Object` joins the two identical class trees. B::SoN stamps `$self` and constructors with it. After its other type passes, B::SoN finds every sub a method call can reach, and gives the call the join of what they return. Chalk only restores the types.

**Tech Stack:** Perl 5.42+ (`feature 'class'`), XS/C in B::SoN, Sereal protocol 5.

**Spec:** `docs/specs/2026-12-26-types-as-objects-design.md`

## What is untyped today

Measured on the wire of Chalk's whole library (stage A's final wire, `l7.srl`):

| Untyped | Count | Typed by |
|---|---|---|
| method calls | 9,295 | this stage, in part |
| reads of `$self` | 4,032 | this stage |
| `NewObject` (what a constructor makes) | 425 | this stage |

**Every sub's return type starts as `List[Scalar] | Void | None` [decided]:** it gives a list, or is called for nothing, or never returns. A call's context picks the part: `Scalar` in scalar context, `List` in list context or the caller's, `Void` in void context. A call to a sub that always dies is `None` in any of them. Everything below narrows from there.

Most method calls narrow without knowing the receiver. `$x->operation` can only reach a method called `operation`; the library has 112. One, the abstract parent's, only dies, and the others return a `Str`. So the call is `Str`, whatever `$x` is.

The union must take every override, not the parent's type alone: of the library's 342 overrides typed on both sides, 179 return something their parent's type does not cover.

A first count, by name only and with today's return types:

| Method calls | Count |
|---|---|
| every method of that name has a known return type | 6,217 |
| some method of that name has an unknown return type | 2,659 |
| no method of that name in the program (`can`, `isa`, ...) | 419 |

The 6,217 is an estimate: it did not look at the call's context (list or scalar). About 3,200 of them come out as plain `Scalar`: true, but no help to T2 until stage C types fields.

## Global Constraints

- The two trees are identical except in name; `==` compares types.
- **A wrong type is a silent wrong answer.** Where a rule is unsure, the call keeps its context's type: `Scalar`, `List` or `Void`.
- No compiled program's output changes. The LLVM text may.
- The loader does no type work beyond restoring objects.
- Chalk's lib loads only Chalk modules and pragmas; classes and signatures only; postfix dereference only; no `\&name` and no array slice `@a[1, 2]` (Chalk's own parser reads neither).
- `SON_PP=1`, B::SoN with no C, writes the same wire as with C.
- Both repositories land together, on wip. `pu` waits for perigrin and the full validation.
- A test is seen failing before its fix.

## Decisions this plan makes

- **Only `class` classes get `Object[Foo]`.** A blessed hash stays `BlessedRef` or what it is now: its class can change at run time.
- **`Object[Foo]` means Foo or any subclass of it.** So a call on it reaches Foo's method and every override below Foo.
- **`Object` types stay apart in a join; plain types join as today.** `Object[A]` with `Object[B]` is their union; `Int` with `ArrayRef` is still `Scalar`. Past 8 members a union is its nearest plain type.
- **T2 and the loader see the plain type.** `is` and `stamp_name` answer `Object` for `Object[Foo]`, so none of their comparisons change.
- **Return-type records on the wire keep plain names.** Only node stamps carry the class. Nothing reads a class from a record yet.
- **No repeat-until-stable over recursion.** A call whose answer depends on itself keeps its context's type. Stage C's shared algorithm (the pvm + Chalk design) covers it.
- **A call that has succeeded says what its receiver is.** After `$n->shape`, `$n` is an object of a class that has `shape`. This picks the subs later calls on `$n` reach. `$n` keeps its own type: giving it a new one partway through a sub is chalk #751.
- **`List[Scalar]` is written `List`** until stage C has `Parameterized`. In the lattice `Scalar` is already below `List`.
- **`Parameterized` and `Intersection` wait for stage C**, which first needs them.

## File Structure

| File | Job |
|---|---|
| both `MOP/Type.pm` | `Type::Object`, wider `Type::Union`, `plain` |
| chalk `lib/Chalk/Sereal/Decoder.pm` | restores the new class |
| chalk `lib/Chalk/IR/Node.pm`, B::SoN's node base class | `stamp_name` answers the plain name |
| B::SoN `son_stamp.c` | numbers for types made as it runs |
| B::SoN `lib/SoN/FromOptree.pm` | stamps `$self` and constructors |
| B::SoN `lib/B/SoN.pm` | `_reachable_subs`, `_return_type_in`, `_stamp_method_calls` |
| chalk `lib/Chalk/IR/Analysis.pm` | `_type_calls_returning_self` deleted |

## Review Focus

1. A method made at run time (`*{"Foo::x"} = sub`, a string `eval`, `AUTOLOAD`): the call keeps its context's type. (Task 4)
2. A method overridden in a subclass, called on the parent's type: both return types count. (Task 4)
3. A program's own `can` or `isa`: its return type joins perl's. (Task 4)
4. One method returning a list in one call and a scalar in another: each call has its own context's type. (Task 5)
5. B::SoN's own classes, loaded in the same process (`SoN::IR::Node::inputs`): never taken for the program's. (Task 4)

---

### Task 0: What it is measured against

- [ ] **Step 1:** Copy chalk's `lib` at `acf4af6ad` into the scratchpad. Save its wire, the 427 corpus wires, and the LLVM text and output of each corpus program, all from B::SoN `807cba0f`.
- [ ] **Step 2:** Count the untyped method calls, `$self` reads and `NewObject`s on that wire. Expected: close to 9,295, 4,032 and 425.
- [ ] **Step 3:** In the design doc, record that "nothing known yet" is no type object at all, and that `None` is only a value proven never to exist. Commit.

### Task 1: `Type::Object` and wider unions, both trees

**Files:** Modify both `MOP/Type.pm`; tests chalk `t/bootstrap/mop-type.t`, B::SoN `t/mop-type.t`

**Interfaces, produced (both trees):**
- `Type->object($class, @ancestors) -> Type`: nearest ancestor first. Name `Object[$class]`; parent is the first ancestor's type, or `Object`
- `Type::Object :isa(Type)`: `$t->class -> Str`
- `Type->union(@types) -> Type`: flattened, members below another dropped, sorted by name; one member is itself
- `$t->plain -> Type`: `Object[Foo]` gives `Object`; a union gives the join of its members' plain types; any other gives itself
- `$t->is(@names) -> Bool`: now asked of `plain`
- `FREEZE` gives only strings and arrays of strings; `THAW` gives back the one object

- [ ] **Step 1: Write the failing tests:**

```perl
my $base = Chalk::MOP::Type->object('Base');
my $foo  = Chalk::MOP::Type->object( 'Foo', 'Base' );
my $bar  = Chalk::MOP::Type->object( 'Bar', 'Base' );
my ( $str, $undef, $int ) = map { Chalk::MOP::Type->named($_) } qw(Str Undef Int);
is( $foo->name, 'Object[Foo]' );
ok( $foo == Chalk::MOP::Type->object( 'Foo', 'Base' ), 'one object' );
ok( $foo->is_subtype($base) && $foo->is_subtype( Chalk::MOP::Type->named('Ref') ) );
ok( !$base->is_subtype($foo) );
is( $foo->join($bar)->name, 'Object[Bar]|Object[Foo]' );
ok( $foo->join($bar) == $bar->join($foo) );
ok( $foo->join($base) == $base );
is( $foo->join($undef)->name, 'Maybe[Object[Foo]]' );
ok( $foo->join($str)->plain == Chalk::MOP::Type->named('Scalar') );
ok( $foo->join($bar)->join($undef)->is('Maybe[Object]') );
is( $int->join( Chalk::MOP::Type->named('ArrayRef') )->name, 'Scalar', 'plain types join as before' );
```

  Also: nine unrelated classes join to `Object`; `meet` of `Foo` and `Bar` is `None`; every plain pair answers as in stage A's table.
- [ ] **Step 2:** Run both tests. Expected: FAIL, no method `object`.
- [ ] **Step 3:** Implement in Chalk's file; copy it to B::SoN with the prefix swapped.
- [ ] **Step 4:** Run both, and `t/bootstrap/types-are-the-same-on-both-sides.t`. Expected: PASS.
- [ ] **Step 5:** Commit in both repositories.

### Task 2: On the wire, and in B::SoN's C

**Files:** Modify `lib/Chalk/Sereal/Decoder.pm`, `lib/Chalk/IR/Node.pm`, B::SoN `son_stamp.c`; tests `t/bootstrap/sereal-decoder-types.t`, B::SoN `t/xs-the-types-are-as-perls.t`, `t/wire-types-are-objects.t`

**Interfaces, consumed:** Task 1's. **Produced:** `son_stamp_type(sv)` answers for any type object; `son_stamp_join`, `son_stamp_meet` and `son_type_below` ask Perl's method when either type is not a plain one or its `Maybe`, and keep the answer. `$node->stamp_name -> Str`: `plain`'s name, `''` with no stamp.

- [ ] **Step 1: Write the failing tests.** Decoder: `Object[Foo]`, `Maybe[Object[Foo]]` and `Object[Bar]|Object[Foo]` come back as Chalk's one object, with their ancestors, also when met many times; `SoN::MOP::Type::Other` is refused by name. C: the same types give Perl's answers for subtype, join and meet, against each other and every plain type.
- [ ] **Step 2:** Run them. Expected: FAIL, "an object of class SoN::MOP::Type::Object, which is no type" and "not a type".
- [ ] **Step 3:** Implement. A new type's number is the next free one; the table grows.
- [ ] **Step 4:** Run them. Expected: PASS. The library's wire is byte for byte Task 0's, with C and with `SON_PP=1`.
- [ ] **Step 5:** Commit in both repositories.

### Task 3: `$self` and constructors say their class

**Files:** Modify B::SoN `lib/SoN/FromOptree.pm`; test `t/wire-an-object-says-its-class.t`

**Interfaces, produced:** `_object_type($class) -> Type`: from `mro::get_linear_isa`, `class` classes only; undef for a package.

- [ ] **Step 1: Write the failing test:**

| Program | Type on the wire |
|---|---|
| `class Foo { method m { $self } }`: `$self` | `Object[Foo]` |
| `Foo->new` for a `class` | `Object[Foo]` |
| the same for `class Bar :isa(Foo)` | `Object[Bar]`, a subtype of `Object[Foo]` |
| `$self` in a `sub {}` inside a method | `Object[Foo]` |
| `package P; sub new { return 5 }`, `P->new` | not an `Object` (wrongly `Object` today) |
| `sub f { my $self = shift; $self }` | not an `Object` |

- [ ] **Step 2:** Run it. Expected: FAIL on every row but the last.
- [ ] **Step 3:** Implement. `$self` is a method's own invocant slot, never a variable known by its name alone.
- [ ] **Step 4:** Run it, and count on the library's wire. Expected: PASS; untyped `$self` reads and `NewObject`s at 0, or each one left is named in the ledger.
- [ ] **Step 5:** Run chalk's T2 tests on it and compare the corpus programs' output. Expected: no new failure, same output. Commit.

### Task 4: Which subs a method call can reach

**Files:** Modify B::SoN `lib/B/SoN.pm`; test `t/the-subs-a-method-call-can-reach.t`

**Interfaces, produced:** `_reachable_subs($call) -> ArrayRef[Str] | undef`: graph names, sorted; undef when they cannot all be known. `%PERLS_METHODS`: `can` is `Maybe[CodeRef]`, `isa` and `DOES` are `Boolean`.

- [ ] **Step 1: Write the failing test,** one program a row:

| Call | Answer |
|---|---|
| `$x->m`, `m` in classes A and B | `A::m`, `B::m` |
| the receiver is `Object[A]`, `B :isa(A)` overrides `m` | `A::m`, `B::m` |
| the receiver is `Object[A]`, unrelated `C::m` exists | `A::m` |
| `$self->SUPER::m` in B | `A::m` |
| the program stores a sub into a glob whose name it works out | undef |
| the program has a string `eval` of unknown code | undef |
| a class of the program has `AUTOLOAD` and no `m` | undef |
| a loaded module that B::SoN does not translate has an `m` | undef |
| `$x->inputs`, where only B::SoN's own classes have one | no sub of `SoN::` is named |

- [ ] **Step 2:** Run it. Expected: FAIL, no such function.
- [ ] **Step 3:** Implement on `ModSets::_user_subs`, and take the test for later-made classes out of `closed_method` so both use one copy.
- [ ] **Step 4:** Run it, and B::SoN's `closed_method` tests. Expected: PASS. Commit.

### Task 5: The type of a method call

**Files:** Modify B::SoN `lib/B/SoN.pm`; test `t/a-method-call-is-typed-by-what-it-reaches.t`

**Interfaces, consumed:** Tasks 1 and 4. **Produced:**
- `_return_type_in($graph, $want) -> Type | undef`: joins every `Return`; `None` for a sub that always dies. In list context it is `List` when any return is a list or a bare `return`; undef when a return is untyped, or when `$want` is `caller` and the two contexts differ
- `_stamp_method_calls(\%graphs, \%classes)`: run inside the second loop of `_resolve_deferred_stamps`, after `_stamp_calls_from_callees`; fills only `Unknown`
- `_floor_calls(\%graphs)`: run last, on every call to a sub still `Unknown`, method or not: `Scalar` in scalar context, `List` in list or the caller's, `Void` in void

- [ ] **Step 1: Write the failing test:**

| Call | Type |
|---|---|
| `A::m` returns 1, `B::m` returns 2 | `Int` |
| `A::m` returns 1, `B::m` returns `"x"` | `Str` |
| `A::m` returns 1, `B::m` has a bare `return`, scalar context | `Maybe[Int]` |
| the same, list context | `List` |
| `m` is `return @a`, scalar context | `Int` |
| `m` returns `$self`, in A and in B | `Object[A]\|Object[B]` |
| `m` always dies in A and returns 1 in B (`operation`'s shape) | `Int` |
| `$x->can('m')` | `Maybe[CodeRef]` |
| the same, where a class of the program has `method can { 1 }` | `Scalar` |
| `B::m` returns an untyped value, scalar context | `Scalar` |
| the same, list context | `List` |
| `$code->(1)`, scalar context | `Scalar` |
| `$x->m;`, void context | `Void` |
| the same, where every `m` always dies | `None` |

- [ ] **Step 2:** Run it. Expected: FAIL on every row.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run it, B::SoN's `wire-*.t`, and the library's wire with C and with `SON_PP=1`. Expected: PASS, the same wire both ways.
- [ ] **Step 5:** Count again. Expected: no `Unknown` call to a sub. Report how many have only their context's type, by reason. Commit.

### Task 6: What earlier calls say of the receiver

**Files:** Modify B::SoN `lib/B/SoN.pm`; test `t/a-call-that-succeeded-says-what-its-receiver-is.t`

**Interfaces, consumed:** `_reachable_subs`. **Produced:** `_receiver_classes($call) -> ArrayRef[Str] | undef`: the classes that have every method already called on the same value, at points every path to `$call` passes. `_reachable_subs` asks it.

Only a name declared with `method` everywhere proves an object: perl refuses it on a string and on a blessed hash. One declared with `sub` also takes a class name.

- [ ] **Step 1: Write the failing test:**

| Program | Subs `$n->value` reaches |
|---|---|
| `$n->shape; $n->value`, `shape` only in Node and below | those of Node and below |
| `$n->shape if $c; $n->value` | every `value` |
| `$n->value; $n->shape` | every `value` |
| `eval { $n->shape }; $n->value` | every `value` |
| `$n->shape; $n = $m; $n->value` | every `value` |
| `shape` is a `sub` in one class | every `value` |

- [ ] **Step 2:** Run it. Expected: FAIL on the first row.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run it. Expected: PASS. Report how many calls reach fewer subs; at most 1,005 by the first count, which ignored order and branches.
- [ ] **Step 5:** Commit.

### Task 7: Chalk stops working it out

**Files:** Modify `lib/Chalk/IR/Analysis.pm`; test `t/bootstrap/ir/t2-a-method-call-has-its-own-type.t`

- [ ] **Step 1:** Write a test that runs Task 5's programs through T2 and compares each output with perl's. Run it. Any difference is a wrong type or a T2 rule that trusted `Unknown`: fix the cause.
- [ ] **Step 2:** Delete `_type_calls_returning_self` and its caller. Run chalk's `t/bootstrap/ir`. Expected: PASS.
- [ ] **Step 3:** Commit.

### Task 8: Validation

- [ ] **Step 1:** Both whole suites, the test lists checked against `git ls-files`. Expected: only the failures known after stage A.
- [ ] **Step 2:** Census, corpus gate, deparser, `wire-verify.t`, `tools/self-host.pl`. Expected: 422, PASS, 427 of 427, PASS, `LOST=0`.
- [ ] **Step 3:** The probes that call a method, against the last full run. Expected: none newly `WRONG`, `TIMEOUT` or `LOUD`.
- [ ] **Step 4:** A fresh review of both branches. Fix what is critical or important.
- [ ] **Step 5:** Report the counts before and after. Push both repositories to wip.

## Later, not in this stage: warn where a method call has no type guard

Perigrin, 2026-12-27: for pvm, and for Chalk's own producer when it is hooked up. B::SoN does not do it.

```perl
sub _is_list ($n) {
    $n->shape('list');   # warn: no guard, $n could be anything, and perl may die here
    $n->value;           # no warning: $n has a shape by now
```

- **A guard** is one every path to the call passes: `$n isa Foo`, where Foo and every class below it have the method; `$n->can('shape')`; an earlier call on the same value that proves it. `blessed $n` alone does not say which class.
- **Two cases:** nothing is known of `$n`; or its type includes something without the method.
