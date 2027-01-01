# Types by flow analysis

**Status:** 2027-01-01. All ten stages are on `pu`. The numbers of stage 1 are under "Before the work", and
what was built otherwise than this document first said is under "Changed since".

Points marked **[decided]** are perigrin's. Points marked **[proposal]** are
Claude's and are open to correction.

The algorithm itself is specified in a paper that is published on pvm.tools ("the paper"
below; its repository is private for now). This document says how Chalk builds it: which part does what, in which
order, and how we know that it is right. Where the two disagree about a type, the
paper is right. Its text is not copied here. Its test programs are, as corpus tests.

## Why

`Chalk::IR::Analysis::Types` is 4,159 lines: a chain of passes in an order that was
found by trial. Most start from what the producer wrote and make it narrower. It
leaves much untyped. T2's own source, 2026-12-29 (3,200 subs, 150,876 values):

| Type | Values | Share |
|---|---|---|
| `Scalar` | 52,770 | 35% |
| `Unknown` | 10,330 | 7% |
| all others | 87,776 | 58% |

Most of the loosely typed ones are element reads (14,249), Phis (11,866), variable
reads (11,758) and calls (7,425). Those are what a flow analysis is for: each
depends on what the rest of the program does.

It is also most of the time spent loading a program: 156 of 182 seconds here, on a
machine that was busy with other work.

## Goal

One analysis that gives every value a type, such that

> every value that a run of the program has at a point is in the type found there.

Too wide costs speed. Too narrow is a bug. A rule that must choose takes the wider.

**Not goals:** reporting type errors to a programmer; keeping the reason for each
type; two compiled entries for each sub ("not yet" **[decided]**); removing code
that the types show is never reached; the front end's choice between two readings
of the source, which comes with the front-end work; the Typed Perl compiler.

## Who does what

| Level | Where | What it does |
|---|---|---|
| T1 | the graph, from B::SoN or Chalk's own front end | the program, constants, the types perl declares |
| analysis | `Chalk::IR::Transform::Pi`, before Flow | puts a Pi node on each arm of a test **[decided: a separate pass]** |
| analysis | `Chalk::IR::Analysis::Flow` | finds the type of each value |
| analysis | `Chalk::IR::Transform::Coercions`, after Flow | makes each conversion a node |
| T2 | the LLVM target | reads finished types; finds none itself |

None of these three may load anything of B::SoN, or ask who made the graph.

`Flow` isa `Chalk::IR::Analysis`, as `Ownership` is **[decided]**. Its `run` takes the
graphs and the MOP. It writes `stamp` on each value when it has finished, and
nothing before.

## The types

### Inside Flow

Flow works with a type of its own, `Chalk::IR::Analysis::Flow::Type` **[proposal]**:

- a **set** of the lattice's types. `Int | ArrayRef` stays both, and does not become
  `Scalar`: a later `ref $x` can then still tell them apart;
- with `True`, `False`, `Inf` and `NaN` as members, which the lattice does not have.
  They are private to Flow for now **[decided]**: no node, wire or T2 code names them.
  Two Ints can add up to `Inf`, and only `False` is a string that is no number;
- for a list, a type to each of the first 8 positions, and one for the rest;
- for a reference, the places it may lead to; for an object or a class name, the
  classes it may be;
- for a string, whether its conversion to a number is known to be clean.

### On the graph

A finished type is written as a `Chalk::MOP::Type`, which stays as it is, on both
sides. So the wire does not change. What it cannot say becomes wider:

| Flow has | The stamp is |
|---|---|
| `True`, `False` | `Boolean` |
| `Inf` or `NaN` with numbers | `Num` (T2's `Num` is a double, which holds both) |
| `Undef` and one type T | `Maybe[T]` |
| members with no common type | their join, often `Scalar` |
| a list | `List` or `Array` |
| nothing ever arrives, at a call that never comes back | `None` |
| nothing ever arrives, elsewhere (a sub nobody calls) | T1's own, or `Scalar` or `List` |

`Int` means a whole number, not one that fits 64 bits **[decided]**. Whether it fits
is a question for T2 and the integer ranges, as today.

After Flow no value has the type `Unknown`. What cannot be worked out is `Scalar`,
or `List` for several values.

## The loop

Every value starts at `None`: nothing has arrived yet. A list of work holds the
nodes to look at. Looking at one applies its rule to the types of what it reads. If
the result adds something, it is joined to what the node had, and everything that
reads the node goes on the list. When the list is empty the types are finished.

```perl
sub down ($n) { return $n <= 0 ? 0 : down( $n - 1 ) }    # 0 is an Int; the call gives what down gives: None, then Int
```

Four rules keep it right:

1. **Join, never replace.** A type only grows, so the loop ends.
2. **More in never gives less out.** Then there is one answer, whatever the order of
   the work.
3. **Nothing reads a type before the loop has ended.** Until then they are too narrow.
4. **A missing type is not dropped.** What cannot be read gives `Scalar`.

What a node reads is more than its inputs: an element read also reads every write
that may reach it, and a parameter reads each call's argument. Flow keeps those
edges itself, in tables that hold the nodes, and visits in the order of the graph,
so that two runs do the same.

## Places

A `my` variable that nothing else can reach is already a value in the graph, and
needs no more. Everything else is a **place**: a captured or package variable, a
field, an element. T1 has what is needed: a read names the memory it reads, and a
store, a call and a merge each make a new one.

To type a read, Flow walks back from its memory:

| It meets | What the read has |
|---|---|
| a store by the same path | what was stored; the walk ends |
| a store that may be to the same place | that, joined with what is found further back |
| a call, an overloaded operator, a `DESTROY` | what the subs it may run write there, joined the same way |
| a merge of paths, or the top of a loop | the join of each way |
| a Pi of the same path | what the test left |
| the start of the sub | the join of every write to the place in the program |

`B::SoN::ModSets` answers part of this for B::SoN's own use. Flow has its own table
of what a sub may write, from the graph, because a second front end has no ModSets.

## Tests and Pi nodes

A Pi node is the same value, read where a test has proved something of it:

```perl
sub size ($x) {
    if ( defined $x ) { return length $x }    # reads Pi($x): Undef is gone
    return 0;                                 # here $x is Undef
}
```

- The Pi pass runs before Flow. It adds a Pi for each arm of a test that proves
  something: `defined`, truth, `ref`, `blessed`, `reftype`, `isa`, `can`, `is_bool`,
  `looks_like_number`, a comparison of `ref $x` with a name, and a pattern only a
  number matches. What reads the value in that arm then reads the Pi.
- Flow finds its type. A Pi that proves nothing in the end is taken out again.
- A Pi hangs on the arm it belongs to, so what reads it cannot move above the test.
- T2 makes no code for it: its value is its input's.
- An operation that came back proves something too. After `$x->run`, `$x` was not
  undef.

**It replaces the narrow form in B::SoN**, a `Coerce` from `Maybe[T]` to T in the body of
`if (defined $x)` **[decided]**. This is the one change to the wire.

`looks_like_number($x)` does not make `$x` a number. It proves that converting it
gives no warning. The text is still there:

```perl
my $x = '007';
say $x * 2, " $x";    # 14 007
```

## Calls

- **Which subs.** By name, by the classes the invocant may have, or by where a code
  reference may lead. Several give the join.
- **What it gives.** The join of every `return` and of the last statement, for each
  context it is called in. The loader's copies for list and scalar context stay.
- **What a parameter has.** The join of the arguments of every call, and the default.
- **Who may call.** The whole program is read, so nobody else does. A test that loads
  a part of a program says so, and its parameters are then `Scalar`.
- **What cannot be read** gives `Scalar`, and may write whatever it can reach.

**A parameter that is only read as a number is a number**, whoever calls:

```perl
sub area ($w, $h) { return $w * $h }
say area( '3.0', 4 );    # 12
```

`*` is all that reads `$w`, so `$w` is a `Num`, and the call must hand over a number.
That is only true once the conversion is on the caller's side. So until stage 10 such
a parameter has the join of its arguments, like any other.

## Coercions

Today T2 converts inside the operator: `$w * $h` gets two scalars and turns each into
a number. After stage 10 a conversion is a node of its own **[decided]**:

- one for each value and type, however many read it;
- none where the type fits already;
- for an argument, on the caller's side, after a default with `//` or `||`;
- inside the sub, where some path does not read the parameter and the conversion may
  run an overload.

T2 may move one that cannot be seen to run. T2 prints none of perl's conversion
warnings, and B::SoN refuses `use warnings FATAL`, so today only the conversion of
an object can be seen. If T2 learns to warn, one of a string or an undef can be seen
too, and the choice between one warning and one for each read comes back.

`0 + $x`, `$x - 0`, `1 * $x`, `$x / 1`, `"" . $x` and `!!$x` are conversions written by
hand. They may become `$x` only where its type already fits: `0 + "3.0"` is `3`.

## Matches

A match that succeeded gives `$1` a type from its pattern: `Str` if the group must take
part, `Maybe[Str]` if it may be passed over, `Undef` if there is no such group. A
pattern that is not known as text gives `Maybe[Str]`. A match that failed writes
nothing.

Where a call may run the same match again, T1 names the memory the capture is read
at. After such a call the type is what the pattern gives, without what a test proved.

## What a builtin takes and gives

The rules for operators and builtins are data. Flow has no list of names in it, and a
test holds it to that, as one holds T2.

**The data is `CORE.tpm` [decided].** pvm builds its tables from that file, and Chalk will do
the same. Both projects have the same file, byte for byte. A fact is stated once, and
a mistake is corrected once for both.

- **Its own grammar, on top of Chalk's [decided].** It is Perl's grammar plus types,
  as pvm does it. See below.
- **[proposal]** A tool parses the file with it and writes a Perl module, which is
  committed. A test makes it again and compares. So a compiled Chalk needs no file at
  run time.
- **[proposal]** A test compares Chalk's copy with pvm's where a checkout of pvm is there.
- `BuiltinTable` and `TypeLibrary` keep their methods, and answer from the module.
  A fact that `CORE.tpm` has no word for stays in `BuiltinTable` until pvm's file has
  one. Adding a word changes pvm, so each is asked for first.
- The parser rejects a reading of the source by the signatures in `TypeLibrary`, which
  names few builtins. More signatures would make it reject more. So the parser keeps
  the list of builtins it checks today, until the front-end work.
- Where the file and Chalk's tables differ, perl decides. The list goes to perigrin.

**The Typed Perl grammar.** It will be the base of a Typed Perl compiler later **[decided]**, so
it is a grammar for typed Perl, and `CORE.tpm` is its first user. A second BNF file holds
only what types add to Perl: type expressions, typed parameters, return types, `multi
sub`, a sub named by an operator (`sub +`), and attributes with arguments
(`:infix(ADD)`, `:tighter(<<)`). It adds rules, and adds alternatives to rules of
`docs/chalk-bootstrap.bnf`. It changes none of them, and the Perl grammar does not name
it. A default, `$class = __PACKAGE__`, is then parsed as the same expression is in a
`.pm` file.

- **A sub may have a body or end in `;`.** Only the second is in a `.tpm` file. The
  grammar has both, and that is all that is done now for the compiler.
- **Types and declarations have actions of their own**, apart from what `.tpm` files do
  with them. A type expression gives a `Chalk::MOP::Type` where that has the type, and
  keeps the parts that it does not have, such as `Inf`, for Flow.
- **Not now:** typed `my` and fields, bodies compiled with their declared types, and
  errors for a program that breaks them. Flow will take a declared type as a
  parameter's type when they come.
- **What a `.tpm` file may hold is narrower than what the grammar can parse**: `sub`,
  `multi sub`, `package` and `our`. Any other statement is refused by name.
- **The circle.** Parsing the file needs operators and their precedence, and those come
  from the file. So the parse uses the committed tables, one build behind, and never the
  ones it is making. A test parses the file again with the new tables, and must get
  the same facts. The first build uses the tables written by hand.
- **The Perl grammar must not notice.** Chalk's own files give the same trees with and
  without the second file in the tree.

## What must move out of `Types.pm` first

Not all of it is about types. These parts are needed as they are:

| Part | Goes to |
|---|---|
| connecting calls to subs, methods, `AUTOLOAD`, globs; building the MOP from the wire | `Chalk::IR::Analysis::Calls` |
| rewriting tied scalars, formats | the same |
| integer ranges (`integer_intervals`, `int_is_iv`), which T2 asks for | `Chalk::IR::Analysis::Ranges` |
| what an array surely lacks, which `DefinedOrFold` asks for | Flow answers it |

Everything else goes when Flow takes over.

## Stages

The order is perigrin's choice **[decided]**. Each ends with a clean validation and a push to `pu`.

| | Stage | Done when |
|---|---|---|
| 1 | Measure. Record types, times and memory for five programs and T2 itself. Copy the paper's test programs into the suite, and build their harness | the numbers are in this document |
| 2 | Move the parts above out of `Types.pm` | every result is the same as before |
| 3 | The Typed Perl grammar, `CORE.tpm` in Chalk, and the tables built from it | all 345 declarations of `CORE.tpm` parse; reading them with the new tables gives the same facts; the Perl parser gives the same trees; each difference from the old tables is decided |
| 4 | Flow: the loop, constants, operators, control. It runs beside `Types`, and nothing uses it | its cases pass; the order of work changes nothing |
| 5 | Places: references, aliases, closures, fields, elements, `DESTROY` | the same |
| 6 | Calls: parameters, returns, contexts, lists, classes | the same; T2's own source has no `Unknown` |
| 7 | The Pi pass. B::SoN's narrow form goes | the same |
| 8 | Matches | the same |
| 9 | The build that checks types as a program runs. Then T2 uses Flow's types, and `Types.pm` is deleted | the T2 suite passes in that build; the self-compile is identical |
| 10 | Coercions become nodes; a parameter only read as a number is one | the same |

**Why coercions come last.** With `$w` typed as a number and no conversion at the call,
T2 would multiply the bits of a string. Stage 9 alone cannot do that, and stage 10
changes both at once.

## Before the work

Measured on 2026-12-29. "Values" are the nodes that have a type. "Load" is the time to read
the wire and make the graphs, under perl, and "types" is the part of it `Types.pm` takes.

| Program | Wire | Subs | Nodes | Values | `Scalar` | `Unknown` | Load | Types | Peak |
|---|---|---|---|---|---|---|---|---|---|
| `closures.pl` | 4 KB | 3 | 36 | 24 | 5 (21%) | 0 | 0.02 s | 0.01 s | 17 MB |
| `class_fields.pl` | 14 KB | 7 | 137 | 98 | 14 (14%) | 6 (6%) | 0.08 s | 0.06 s | 18 MB |
| `control_flow.pl` | 4 KB | 1 | 70 | 48 | 0 | 0 | 0.02 s | 0.02 s | 17 MB |
| `earley-ambiguous.t` | 1,168 KB | 146 | 8,941 | 6,473 | 2,562 (40%) | 364 (6%) | 5.59 s | 4.74 s | 56 MB |
| the loader, as a program | 6,063 KB | 1,269 | 59,181 | 41,790 | 13,578 (32%) | 2,164 (5%) | 36.93 s | 31.87 s | 237 MB |
| T2 itself | 20,085 KB | 3,203 | 209,818 | 151,091 | 52,838 (35%) | 10,346 (7%) | 164.77 s | 144.79 s | 758 MB |

The first three are in B::SoN's `t/corpus`, the fourth in Chalk's `t/bootstrap`.

T2 lowering its own source, the whole run:

| | Time | Peak |
|---|---|---|
| T2 under perl | 531 s | 3,090 MB |
| the compiled T2 | 711 s | 4,465 MB |

Other jobs ran on the machine during both, so the times are upper limits. The peaks are not affected.

Today's types at the paper's marks, for the 366 programs with graphs (542 marks with a value):

| Today's type is | Marks |
|---|---|
| the marked one | 213 |
| wider | 260 (`Scalar` 202, `Unknown` 40, another 18) |
| **too narrow** | 49 |
| **a different one** | 20 |

So at 69 marks today's type is wrong, not only vague.

What the compiled programs print, against perl: 26 print something else or stop, and
`t/corpus/flow/differs.tsv` says why for each. 78 more are refused by T2.

## Changed since

perigrin approved each of these after the document was written. Where the text above says otherwise, this is right.

- **A type on the graph can be a union**, such as `Int | ArrayRef`, and `True`, `False`, `Inf` and `NaN` are types of
  `Chalk::MOP::Type`. So the table under "On the graph" no longer holds for those, and the wire carries them
  (2026-12-31).
- **The wire names the parents of each class**, as `@ISA` has them (2026-12-31). So the narrow form is not the only
  change to the wire.
- **`CORE.tpm` is pvm's as of 2026-12-30.** pvm has since marked `exec` with `:may_exit`. Chalk does not take that:
  a new `CORE.tpm` is being written (2027-01-01).

An object held in a variable still has every class of its place. Only one that a constructor just made has the class
its call names. That is wider than the paper, and never narrower.

## How we know it is right

1. **perl.** Chalk's tests for Flow are programs with the types expected at marked
   lines. Each also runs under perl, and every value seen there must be in the type.
2. **The paper's programs.** 472 of them, with 704 marked types. They are copied into
   Chalk's own suite as corpus tests, one file to a program **[decided]**. Only the programs,
   their titles, the arguments they run with and the module they share are copied, and
   not the text around them. A file beside them says which
   version they are from. Chalk gives graphs for 366 of them today and refuses 106 by name.
   Chalk must give the marked type or refuse by name. The refusals are a list in the
   suite, and a program that leaves it or joins it is reported.
   A type wider than the marked one is a failure. What only a checker reports, in 37 of them, is not tested.
3. **The order of work.** The same programs with the work in a random order give the
   same types.
4. **Less certain input.** One constant is replaced by a value not known, or one
   statement made conditional. No type may become narrower.
5. **Every type, as the program runs.** A build with `CHALK_T2_CHECK_TYPES=1` tests
   each boxed value against its stamp and stops by name where it is not in it. The whole T2
   suite passes in it **[decided]**. It does for types what the heap check does for memory.
6. **The usual checks**: probes, corpus, suites, self-compile.

## Risks

- **A type that is too narrow is a silent wrong answer.** Check 5 is there for that,
  and it must exist before stage 9.
- **Cost.** 209,538 nodes, and each read of a place walks back through memory. A long
  walk is kept and used again. **[decided]** (2026-12-30) There is no limit on the time
  or the memory: each stage reports what it costs. From stage 4 to 8 both run only in
  tests.
- **A wider type than today's.** `Types` guesses in places where Flow will not. T2 may
  then refuse something it takes now. Each one is reported and decided before stage 9.
- **Programs in parts.** Some tests load one sub without its callers. They need the
  "who may call" input, or their types get wider.
