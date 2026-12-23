# Construction protocol in the MOP

Approved, 2026-12-16 (v1 and v2 -- the construction graph from B::SoN -- approved; v2 built). Part of the variables-through-the-MOP work
(docs/plans/2026-12-16-variables-through-the-mop.md).

## Problem

`construct_with` in `Chalk::Target::LLVM::Builder::Calls` holds perl's rules
for building an object of the class feature: it walks `:isa` root first,
sets fields in `fieldix` order, picks a given `:param` over a default,
refuses a missing required `:param`, and runs each class's ADJUST blocks.
That is class semantics living in the code generator.

It also splits field defaults in two: a default "made of itself" (a
constant, `[...]`, `{...}`, `Class->method`) is inlined into `new`; any other
default is refused. `field $b = $a * 3` and `field %r = map {...} $l->@*`
are ordinary perl and were refused.

## Prior art

| MOP | Construction | A field's default |
|---|---|---|
| p5-mop-again-seriously-wtf | `new` -> `BUILDARGS` -> `CREATE` -> `mop::class->construct_instance` -> `BUILDALL` | `%HAS`: name => code, run unless the argument was given |
| p5-mop (UNIVERSAL::Object) | the same | `MOP::Slot` = [name, initializer]; `MOP::Slot::Initializer` makes default/required into a CODE ref |
| p5-mop-XS | `construct_instance(metaclass, repr)` | a TODO: "should handle all the attributes ... BUILD" |
| B::MOP | a compile-time MOP built from the optree | tools are visitors: `$mop->accept($visitor)` |
| perl's class feature | `new` runs the class's `initfields` CV, then ADJUST | every field initializer is code in `initfields`, run with the object, the earlier fields set |

Common to all: the metaclass owns construction, and a default is code held
by the field's metaobject. B::MOP shows the compile-time form: the MOP knows
every piece; a tool visits it.

## Design

THE MOP IS PART OF THE IR, as the IR nodes are. B::SoN keeps a copy of
Chalk::MOP (as it keeps its own IR node classes) and uses it to build each
class's construction graph, `K::new`, onto the wire. Chalk loads `new` as it
loads any sub; the Builder has no construction code.

### Metaobjects (both sides: SoN::MOP in the producer, Chalk::MOP in chalk)

- `Class`, `Field`, `Phaser::Adjust`, and `Phaser::FieldInit` -- a field's
  default as code: its graph (`K::__DEFAULT_N`), run on the object being
  built, the earlier fields set; `context` is `scalar` for a `$` field,
  `list` for `@` and `%`.
- `Class->construct_instance($visitor)` -- perl's protocol, at compile time,
  for every call at once (which params a call gives is known only when it
  runs). In order:
  1. the class chain from the root (`:isa`); a class not here, not of the
     class feature, or a cycle: `$visitor->refuse($why)`;
  2. for each class, each field by `fieldix`:
     - a default the producer cannot model: refused by name;
     - a `:param` with a default: `$visitor->field_param_or_init($field)`;
     - a `:param` with none: `$visitor->field_param_or_die($field)`;
     - a default: `$visitor->field_init($field)`;
     - otherwise: `$visitor->field_empty($field)`;
  3. then each of the class's ADJUST blocks: `$visitor->adjust($block, $i)`;
  4. last, `$visitor->no_other_params` (perl's "Unrecognised parameters").

**Amended 2026-12-23 (approved): one field setup a class, as perl's
`initfields`.** `K::new` calls `K::__INITFIELDS(object, params, file, line)`,
which calls its parent's first and then does step 2 for K's own fields
(`Class->initialize_fields($visitor)`; the class record's `init_fields` names
it). Each field's setup is one graph, where every subclass's `new` had a copy.
Step 3 comes after the whole of step 2: every field of the chain is set, then
each class's ADJUST blocks run from the root -- a parent's ADJUST sees a
subclass's fields. FILE and LINE are where `new` was called, for a missing
param's death.

### The producer's visitor: the construction graph

B::SoN's visitor builds `K::new` with its NodeFactory, as perl runs `new`:

- the invocant and the named arguments from `@_`, as a hash of the
  arguments not yet taken;
- `NewObject(class)` -- NEW NODE: the object, of K's field chain;
- `field_param_or_init`: if the argument exists, take it (delete it from the
  hash); else call `K::__DEFAULT_N` on the object in the field's context;
- `field_param_or_die`: the argument, or die as perl does (`Required
  parameter 'x' is missing for "K" constructor`);
- `field_init`: the call of `K::__DEFAULT_N` on the object;
- `field_empty`: undef, or an empty array or hash;
- each store: `FieldInit(object, value)` with `field_index`/`field_stash` --
  NEW NODE, perl's `initfield`: a field set before the object is seen;
- `adjust`: a call of `K::__ADJUST_i` on the object;
- `no_other_params`: if any argument is left, die as perl does
  (`Unrecognised parameters for "K" constructor: ...`);
- return the object.

Initializer and ADJUST graphs are methods of no parameters (the object
first). Every default, a constant's too, is a graph called by `new`.

### Chalk

- The loader loads `K::new` as a sub of K and each `__DEFAULT_N` as the
  field's `FieldInit`, as the wire states them: it invents nothing.
- The Builder lowers `NewObject` and `FieldInit`; a `K->new(...)` is an
  ordinary method call. `construct`, `construct_with`, `_self_made` and the
  inline defaults go. Chalk's start-up metaobjects (`%INC`'s, `%SIG`'s) call
  their class's `new` from the wire.
- Chalk::MOP keeps `construct_instance` (the same protocol): its own front
  end, and the check that a loaded `new` is the one the protocol builds.

### Inlining

Calling every initializer costs a call per field. Folding a constant one
back into `new` is an optimization, left to the future optimizing pass.

### Producer: a default that reads an earlier field

B::SoN gives it a graph of its own (it said "unmodeled" before): its
`FieldAccess` reads are the object's, each at its memory version. A default
reading a lexical outside the class is still unmodeled.

## Tests

- producer: `wire-field-default-reads-an-earlier-field.t` (done); a
  `K::new` graph test (NewObject, FieldInit per field in order, param or
  initializer, the two deaths, ADJUST calls after the fields); SoN::MOP's
  protocol with a recording visitor;
- chalk: `class-construct-instance.t` (the protocol, recording visitor);
  `llvm-a-field-default-reads-an-earlier-field.t` (scalar, map into a hash,
  list into an array, a chain, each object its own); perl's two deaths
  caught by `eval` with perl's messages; the existing class, field and
  ADJUST tests and the census unchanged.

## Then

`Chalk::Impl::INC` goes back to `field %registry = map { ($_ => true) }
$loaded->@*;` and EXISTS to `exists $registry{$key}`: the grep workaround
goes.
