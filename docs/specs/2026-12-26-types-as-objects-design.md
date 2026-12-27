# Types as objects

**Status:** APPROVED (perigrin, 2026-12-26). Nothing here is built yet.

Points marked **[decided]** are perigrin's. Points marked **[proposal]** are
Claude's and are open to correction.

## Why

T2 compiles from what T1 says about each value. Today a type is only a name
(`Int`, `Maybe[Str]`), so a type cannot say *which class* an object is, or what
an array holds. In Chalk's own library (232,343 nodes) 58,117 nodes are stamped
`Unknown`, 9,275 of them method calls. A value T2 has no type for goes in a
tagged slot instead of a native LLVM type.

T2 feature work is paused until the types are right **[decided]**, so that T2
does not grow workarounds for missing types.

## The larger goal

B::SoN's and Chalk's common objects are **identical except in name [decided]**:
`SoN::IR::Node::Add` and `Chalk::IR::Node::Add` have the same fields and the
same methods. The wire carries the objects, and the loader restores them without
working anything out **[decided]**.

Four projects, in this order **[proposal]**, each with its own design:

1. **Types** (this document): small and new, so it tests the approach cheaply.
2. **Node classes that differ:** 23 of the 116 node files, and the base class.
3. **Nodes thawed from the wire:** the loader's translation is deleted.
4. **Program structure:** classes, methods, fields.

## The type classes

The shape is perigrin's prototype: a type is an object with a name and a parent,
and one type is one object, so `==` compares types.

| Class (under `SoN::MOP::` and `Chalk::MOP::`) | Holds | Example |
|---|---|---|
| `Type` | `name`, `parent` | `Int`, whose parent is `Num` |
| `Type::Object` | `class`, `parent` | `Object[Foo]`, whose parent is `Foo`'s parent class's type, or `Object` |
| `Type::Parameterized` | `base`, `args` | `ArrayRef[Int]` |
| `Type::Union` | `members` | `Str \| Undef` |
| `Type::Intersection` | `members` | `Object[Foo] & HashRef` |

`Union`, `Intersection` and `Parameterized` are **[decided]**; making each a
subclass, and `Object` a class of its own, is a **[proposal]**.

The plain types and their parents are today's lattice, unchanged.

A node nothing is known of yet has no type object at all. `None` is a type: the
node is proven never to have a value, as a call that always dies. **[decided]**

### Subtype rules

`A` is a subtype of `B` when the first rule that applies says so:

1. `A` and `B` are the same object, `A` is `None`, or `B` is `Unknown`.
2. `A` is a union: every member is a subtype of `B`.
3. `B` is an intersection: `A` is a subtype of every member.
4. `B` is a union: `A` is a subtype of some member.
5. `A` is an intersection: some member is a subtype of `B`.
6. Both are parameterized: the bases are subtypes, and so is each argument.
7. Otherwise: `A`'s parent is a subtype of `B`. A parameterized type's parent is
   its base.

Rule 1's `Unknown` differs from today, where `Unknown` also means "nobody worked
it out". Stage A keeps today's answer; see Open points.

**`ArrayRef[Int]` is a subtype of `ArrayRef[Num]` [decided].** This is safe on
arrays that change because the element type belongs to a *memory version*: a call
that pushes `0.5` makes a new version, and reads after it see that version's
type.

### One object per type

`make(...)` is the only way to get a type. It tidies, then looks up:

- a union inside a union is flattened, and so is an intersection
- a union member that is a subtype of another is dropped (`Int | Num` is `Num`)
- members are sorted, and a union of one is that one
- past 8 members, or 4 levels deep, it is the nearest plain type **[proposal]**

The limits make sure working out types in a loop finishes.

`Maybe[T]` becomes the union `T | Undef`.

## On the wire

A node's `stamp` is the type object. Sereal writes a shared object once and
points back to it.

Measured with Sereal 7.013 on perl 5.44: a plain `feature class` object dies on
decode ("Attempt to bless into a class"). With `FREEZE` and `THAW` it round-trips,
and shared parts come back as one object. Every type class has both. `THAW` calls
`make`, so a type Chalk already has comes back as that same object.

- **B::SoN** turns on `freeze_callbacks` in its encoder (`SoN::Serialize::Sereal`).
  The C writer puts the type object in the entry where it now puts the name.
- **`Chalk::Sereal::Decoder`** learns `OBJECT_FREEZE` and `OBJECTV_FREEZE`. It
  takes only the type classes, by name, and swaps `SoN::` for `Chalk::`. Any other
  class is refused, as all objects are today.

Types contain no loops: an `Object` holds its class's *name*, not its fields. So
the two limits measured on graphs do not apply here: a loop does not survive
freezing, and nesting stops at 8,192.

## Keeping the two sides identical

One test compares each `SoN::MOP::Type` source file with its `Chalk::MOP::Type`
file after swapping the prefix, and fails on any difference. It replaces
`lattice-agrees-with-chalk.t` and `lattice-agrees-with-b-son.t`. Projects 2 to 4
extend it to nodes and structure.

B::SoN's C code (`son_stamp.c`) works on type numbers. In stage A it keeps them,
each number naming one plain type object.

## How the Unknowns get types (stages B and C)

| Value | Type |
|---|---|
| `Foo->new` | `Object[Foo]` |
| `$self` | `Object[C]`, where `C` is the class the method is in |
| a method call | the union of what the methods it may reach return; the object's class narrows which |
| `->can` and others perl provides | written down once, in a table |
| a read of a variable, field or element | the union of what the stores that reach it put there |
| a parameter | the union of what its callers pass, where every caller is seen |
| a merge | the union of its ways |
| anything really unrestricted | `Scalar`, never `Unknown` |

These depend on each other, so B::SoN repeats them until nothing changes. A type
only ever widens, and the limits above bound it.

Memory merges and variables being written to (12,689 nodes) are not values: they
get no stamp.

A store the compiler cannot see (a call to unknown code) makes an element's type
`Scalar`.

## Stages

Each lands in both repositories together, and is checked before the next starts.

- **A. Same types, as objects.** Names become objects everywhere, on the wire and
  in both code bases (about 115 comparisons in Chalk and 80 in B::SoN). Check: the
  whole library's wire says the same type for every node as before, and every suite
  gives the same results.
- **B. Object types and method calls.**
- **C. Reads, fields, elements and parameters.**

T2 needs one thing: every type answers with its nearest plain type. `Object[Foo]`
answers `Object`, and `ArrayRef[Int]` answers `ArrayRef`. T2 goes on lowering by
the plain type, so better types cannot change its output until T2 asks for more.

## Success

- Stage A changes no result.
- After C, no value is `Unknown`. The count is reported after each stage.
- The loader does no type inference for what B::SoN now types.

## Not in this project

- Narrowing at a branch (SSI): later, with chalk #751. Nothing here prevents it.
- Choosing LLVM types from the new types, and an unsigned integer type.
- Moving the loader's insertion and removal of coercions into B::SoN.
- Projects 2 to 4 above.
- `check($value)` and the predicates from the prototype **[proposal]**: the
  compiler has types, not run-time values, so nothing would call them yet.

**What would make this a failure:** a type that is wrong. An `Unknown` costs speed;
a wrong type gives a silent wrong answer. Where a rule is unsure, it widens.

## Approaches considered

| Approach | Trade-off |
|---|---|
| **Objects on the wire, `FREEZE`/`THAW` (chosen by perigrin)** | Loader has no type code; Chalk's decoder must learn frozen objects |
| A table of type records, nodes pointing by number | No decoder change, but the loader rebuilds objects by hand |
| Longer names, `"ArrayRef[Str\|Undef]"` | Same format, but both sides need a parser |

| Approach | Trade-off |
|---|---|
| **Two trees, identical but for the prefix (chosen by perigrin)** | Every change is made twice; a test enforces it |
| One set of classes in Chalk, built by B::SoN | Cannot drift, but ties B::SoN to a Chalk checkout |

## Open points

1. `Unknown` means both "any value at all" and "not worked out". Stage C should
   leave only the first. If a node must still say the second, it has no stamp.
2. `Glob`, `Code`, `IO` and `Format` sit directly under `Unknown` today. Kept as
   they are.
