# Two-pass type inference for Chalk

**Status:** a design, not built. Saved 2026-12-31 from a Doc that is still being edited; the Doc is
the newer one where they differ. perigrin decides what is under "Decisions that are yours", and "you"
below is perigrin. The order of the work: the speed fixes in today's analysis, then this in B::SoN,
then parity of Chalk's own front end.

**Decided since (perigrin, 2026-12-31):** the wire may carry union types and real booleans.

It replaces parts of [types by flow analysis](2026-12-29-flow-types-design.md), which says how it is
done today. "The paper" is published on pvm.tools; its repository is private for now. Its text is not copied here.

2026-12-31 · perigrin

## The design holds, with four changes

Two passes is the right shape. Climb scope by scope in the producer, write down what each sub does, then finish the leftovers once the whole program is known. It also ends a real waste: B::SoN already types the whole program after building it, and Chalk then types it all again and mostly ignores the first answer.

**The goal is simpler, bounded work, as well as speed.** Two passes with far fewer loops that run until nothing changes leave fewer places for the time to run away.

The design as spoken needs four changes before it is sound, or before it is fast.

1. **A capture nobody has filled yet means “anything”, never “nothing”.** You said captures are left “undefined or wider than normal”. Only “wider” is safe. In today’s rules an empty type means “this never runs”, so an empty hole would quietly delete code.
2. **Pass two has more to do than escaping captures.** Package variables, object fields, array and hash elements, `@_`, and the parameters themselves also cross scopes. It still has to go round more than once, but over those few unknowns and not over every node.
3. **Keep a table of last writes while climbing.** About half of today’s time is spent searching backwards for the last write to a variable or element. Two passes alone don’t remove that search. A table does.
4. **“Unblessed” has to be a member of the class set, not an empty set.** Otherwise “a plain array or a `Foo` object” can’t be written down.

**One big fixpoint was not what made Chalk slow.** Its own profile shows about 2.2 rule runs per item, which is healthy. The time goes on a few rules that are very expensive each time they run. A rewrite that copied those rules into two passes would be slow too.

Rhei gets the same two passes, in a doc of its own: "Two-pass type checking for Rhei".

This is a design to read. Nothing has been changed in any repo.

## How the two passes fit together

Pass one answers everything a scope can answer alone. Pass two answers only what needed the whole program.

```mermaid
flowchart TB
  subgraph P1["Pass one, in the producer (B::SoN first, Chalk's front end later)"]
    direction LR
    O["Operators<br/>arrows from a table, as nodes are built"] --> S["Each sub<br/>callees first; loops settle inside it;<br/>out comes a summary"]
    S --> R["Recursive groups<br/>only the subs that call each other go round again"]
    R --> C["Class or package<br/>fills captures and fields it can see all the writes to"]
  end
  P1 --> W["The wire: graph, types and one summary for each sub<br/>whatever is still unknown is a named hole, read as anything"]
  W --> P2["Pass two, the first step of the T1 to T2 functor<br/>solves the holes across the program, then stamps<br/>only the nodes that waited on one"]
  P2 --> L["Conversions, integer ranges, then lowering to LLVM"]
```

A small program shows the split:

```perl
our $scale = 2;

sub label ($n)    { return "size $n" }     # closed: a string comes out, whatever goes in
sub area ($w, $h) { return $w * $h }       # two arrows: Int, Int gives Int; anything else gives Num
sub same ($x)     { return $x }            # open: what comes out is what went in
sub scaled ($n)   { return $n * $scale }   # waits on $n and on the package variable $scale
sub counter ($n)  { return sub { $n++ } }  # $n escapes: a later call can change it
```

Pass one finishes `label` for good. For the others it keeps a short open part: for `same` that is one line, “the result is parameter 1”. `counter` also marks `$n` as escaped. None of these comments allows for an object with overloading, which the hard cases below cover.

**In your words from the call:** operators are black boxes with known arrows, a sub becomes a black box once its own arrows are known, and a package becomes one after its subs. The layer that has to be added is the recursive group, because subs that call each other have no first one.

**A naming point.** You said “L1 to L2 functor”. In the repo that is T1 to T2, the lowering in `Chalk::Target::LLVM::Builder`. An older note in the same repo uses L1, L2 and L3 for something else, so this doc says T1 and T2.

## Two passes remove about a third of today’s cost, and the table of last writes goes after the rest

These are the bson session’s own measurements from today, on T2’s own graph. The type loop took 746 of the 851 seconds of loading.

| Cost today | Time | Under the new design |
|---|---|---|
| Finding what a read sees: package variables, lexicals, elements, fields | about 397 s, 53% | **Survives, unless pass one keeps the table of last writes** |
| Working out calls, 171,000 runs | 151 s, 20% | Mostly gone: a call reads a finished summary |
| `_hand_on`, handing arguments round again for calls to unknown code | 120 s, 16% | Gone: each call hands its arguments over once, and again only if they grow |
| Hash literals | 19 s, 3% | Survives, once per literal and not once per change |
| Everything else | 59 s, 8% | Smaller, because fewer things are asked twice |
| Facts that wake the whole program, 4 times | spread through the above | Gone, if overloading and `tie` are looked for before pass two starts |
| Order the work is done in | spread through the above | Gone: callees come before callers |

The grouping into rows is mine. The last column is reasoning from the code, not a measurement.

### Why the biggest cost survives by default

Today a read of `$x` walks backwards through every memory step until it meets the write it wants. Each read does that from scratch. My review found the same thing from the other side: in a small test, doubling the number of hash writes made the load four to six times slower.

Moving that walk into a producer changes where it runs, not what it costs. The fix is that **climbing goes forwards**. At each statement the producer already stands behind every earlier write, so it can keep a table of “the last write to `$x` was here” and just look it up. A call updates the table from the callee’s summary, which says what it may write. Where two branches meet, the tables are merged.

For package variables, a sub needs only one question for each variable: what does it hold when the sub starts? T2’s graph had 313,204 runs of that rule. With the table, it’s one hole for each variable that each sub reads.

### What nobody has measured

**How much stays open after pass one decides ****how much faster this gets.** It doesn’t decide whether to build it. If many nodes depend on a parameter or a field, pass two has more to do. Perl code that moves values through `$self->{...}` is the main source, and so is arithmetic, where Int or Num depends on what comes in. So the first stage below counts it on T2’s own graph, before anything is built.

## Pass one fits B::SoN now, and Chalk’s own front end later

The two producers can share the rules as data and the tests, but not the code. Neither may load the other, which is already a settled rule in both repos. And they aren’t equally ready.

|  | B::SoN | Chalk’s own front end |
|---|---|---|
| Feeds real compiles today | Yes, including T2 compiling itself | No, only tests and tools |
| Memory order in its graph | Yes | None |
| Says what a closure captures | Yes, each capture is an input of the closure | No, an outer variable is just its name |
| Types today | A pass over the whole program after building, capped at 8 rounds | Only enough to choose between readings of the source |
| When a scope is finished | When its graph is built | Only once the parse has settled on one reading |
| What it’s missing | An order: it walks subs by name, and closures last | Memory, captures and one settled reading |

**B::SoN goes first,** once the four speed fixes are in. Then comes your parity work, which brings Chalk’s front end up to B::SoN’s graph: memory order, captures and one settled reading. Pass one goes in there after that, with B::SoN’s summaries as the answers to match.

**psc ****has a design of its own too:** "Two-pass types for psc". It doesn’t run inside perl, so it has no hook and no CHECK. Pass one writes a summary for each file, and pass two reads them across files. What it can’t find stays a hole.

### Infer when a scope closes, not while it is open

You said “as we’re building, we climb each scope block”. That works for single operators, and B::SoN does it already. A whole scope has to wait until it is closed, for three reasons:

- A loop’s back edge is added last, so before then the loop’s variables aren’t known.
- B::SoN sometimes revises a graph after a later fact turns up, which you ruled is fine.
- Chalk’s parser builds a graph for every reading, including ones it throws away.

### What pass one does in B::SoN

1. Build each graph as now, with operator types from the table.
2. Use the call graph that `ModSets` already builds. Put subs in order, callees first, and put subs that call each other in one group.
3. For each sub, walk its graph forwards once, keeping the table of last writes. Settle each loop inside that walk.
4. Write the sub’s summary. In a recursive group, start every result at “nothing yet” and go round only that group until nothing grows.
5. At the end of a closure’s enclosing scope, fill the captures that never escape or never change.
6. At the end of a class or package, fill what only it can write, such as fields of a `class` that nothing outside sets.

Step 4 is the one place “nothing yet” is right, because the group is solved to the end before anyone reads it. A hole from outside the scope always starts at “anything”.

`ModSets` gives a head start. It already works out which places each sub writes, through its callees and through recursion. It doesn’t record reads, types, or whether a sub can die.

This replaces B::SoN’s present typing pass (`_resolve_deferred_stamps`). That one never revises a type once it is set, so it can’t be stretched into this.

### What the two producers share

- **The operator table.** `CORE.tpm` is already the agreed source. B::SoN uses it only for what builtins return today, and keeps its own tables for operators.
- **The table of types,** made once by running perl on sample values and asking your two questions of each: does it survive the round trip, and does it behave as the type promises?
- **The tests.** The same Perl file must give the same summary from both.

## A summary says what a sub returns, touches and still waits for

One summary goes on the wire beside each sub, in five parts:

| Part | Example for `sub scaled ($n) { $n * $scale }` |
|---|---|
| Wants: what each parameter must be | `$n` is used as a number |
| Gives: the result, once for scalar and once for list context | Int if both are Int, else Num |
| Touches: places it may read or write, itself or through callees | reads `$main::scale` |
| Lets out: what escapes, through a returned closure, `\`, or a store | nothing |
| Holes: what it still waits for | parameter 1, and `$main::scale` on entry |

### Writes stay in order, and the list says where the sub can stop

(Added 2026-12-31; the Doc does not have it. The rule is the one perigrin settled for Rhei's design.)

A summary keeps the writes to package variables and fields as an ordered list, not as one join of all of them. So a caller can know that `$x` is an Int after the call, where a join gives every type that the sub ever put there.

The last write alone is not enough, because a sub can stop before it:

```perl
our $x = 'start';
sub risky { die "no\n" }
sub fill  { $x = undef; risky(); $x = 5 }
eval { fill() };
say $x // 'undef';    # undef: the last write never ran
```

The list marks three kinds of place:

- **Where the sub may leave early:** a `die`, a call that may die or exit, a call that may leave the caller's loop. Whoever catches it sees what was written up to there, by any of these ways out.
- **Where it calls another sub:** that sub sees the writes so far, not the final ones.
- **Where a write may not happen, or may be to something else:** in a branch, in a loop, or through a second name for the variable. Such a write adds its type to the one there was and does not replace it.

`DESTROY` and signal handlers may write at any time, so they are not in the list.

`ModSets` has no order and does not say whether a sub can die: both are new work for pass one. Today's analysis gives `Str|Undef` for `$x` above, which is right; the program becomes a test when callers begin to read summaries.

### Arrows are found by asking

The voice assistant suggested a summary that lists several arrows, so each caller gets its own answer. That’s sound only with two limits.

- **Keep the few open nodes, not a list of every arrow.** Each caller’s argument types are run through those nodes and the answer is remembered. That gives the same arrows, but only those the program uses. Listing them all up front can blow up: one published checker takes over five minutes on about 2% of functions.
- **Cap it.** After, say, 8 different answers for one sub, join them into one. The number is a guess to be tuned.

**This helps the caller, not the body.** T2 makes one compiled body for each sub, and the spec leaves two bodies for later. So inside `same`, `$x` is still the join of what every caller passes. `same(1)` and `same([])` can each get their own result type, but the code in the middle can’t.

### What changes on the wire

- **A type has to be able to say ****`Int | ArrayRef`****.** Today it can’t: that becomes `Scalar`, and the detail is lost between the producer and T2. B::SoN and Chalk carry the same type class, so both change together.
- **Real booleans, and infinity and not-a-number, have to cross as well.** The present spec keeps them private to Chalk.
- **Each graph needs a place for its summary.** Named subs have a record it can go on. Methods, closures, sort blocks and file bodies don’t, so a map keyed by graph name is simplest.
- **Order:** Chalk accepts both forms, then B::SoN switches, then Chalk drops the old one. That is how the last wire change was planned.

## Pass two has to finish before the functor lowers its first sub

Today’s functor finds no types. It reads finished ones in about 60 places and lowers each sub the first time something calls it. So pass two can’t be mixed in with lowering, sub by sub. It is the functor’s first step, run once for the whole program.

1. **Decide the program-wide facts first.** Is anything tied or overloaded? Which `DESTROY` and signal handlers exist? Today these turn up in the middle and wake everything.
2. **Solve the holes.** There is one unknown for each parameter, package variable, field, group of elements and escaped variable. Start them empty, feed in what each call and write puts there, and repeat until nothing grows. Starting empty is safe here because every sub is on hand and nobody reads a type until the end.
3. **Stamp.** Revisit only the nodes that waited on a hole, once, forwards.
4. **Check.** Every read must hold at least what every write that can reach it puts there. This is your “the types match at every point”, and it makes a good debug switch.
5. **Then today’s later steps:** conversions, integer ranges, lowering.

Calls to code that can’t be seen, such as a string `eval` or a module that wasn’t followed, keep the hole at “anything”.

Step 2 is still a loop to a fixed answer. It can’t be avoided, because a package variable can depend on a sub that reads another one. What changes is that it runs over holes, and not over T2’s 1.6 million items.

### Your point that an Int may have several representations

That fits what’s there. T1 says `Int`, and T2 picks a machine integer, a float or a tagged slot. You asked for a real functor, which means that choosing step by step must agree with choosing in one go. Two facts from the repo:

- **At calls it holds easily.** Every scalar argument and result crosses as a tagged slot, whatever its type.
- **Inside a sub it doesn’t always hold.** The repo already has a measured failure: Int to Num to Str gives a different string from Int to Str for large integers, because Num is stored as a float. That is a fault in how Num is represented, and pass two can’t fix it.

So keep the two jobs apart. Pass two proves what a value is, and the functor chooses how to hold it.

### Coercions that float

What you described on the call, splitting the coercion off the operator so it can move, is in the present spec as its stage 10 and stays. It comes after pass two, because whether a value needs converting depends on its final type.

- **A coercion may move when nobody can see it run.** The value must not be tied or an overloaded object, and it must not cause a warning. Surviving the round trip is enough for a plain string, but it isn’t required: `"1e3"` becomes 1000 with no warning, though it doesn’t come back as `"1e3"`.
- **Where the “isn’t numeric” warning goes is open.** You want to try both places. Neither pass depends on the answer. T2 prints none of perl’s conversion warnings today, and B::SoN refuses fatal ones.

## Hard cases: what needs more than one climb

| Case | What pass one does | What’s left for pass two |
|---|---|---|
| A loop in one scope | Goes round that loop until its variables stop growing, usually two or three times | Nothing, unless the loop depends on a hole |
| Subs that call each other | Goes round that group only | Nothing |
| A sub used before it’s defined | Nothing special in B::SoN: perl has compiled everything first. Chalk’s front end must wait for the end of the file | Nothing |
| A closure that never escapes | The enclosing scope fills its captures | Nothing |
| A closure that escapes | Marks each captured variable that anyone writes | Its type is the join of all its writes. A test on it holds only until the next call that might run a writer |
| `local $x` | A write, and a second write that restores the old value on every way out | Subs called in between see the new value, so `$x` on entry joins both |
| `@_` | A sub that writes `$_[0]` lists “writes argument 1” | The caller’s variable gets that write. A sub that only copies its arguments skips this |
| `$x->{name} = ...` | If the hash was made here and hasn’t escaped, the write replaces the old type | Otherwise the write only adds to what the element may hold |
| Fields | Finishes fields that only the class can set | Fields set through `:param`, or a hash-based object’s keys |
| A method call | Lists the method’s name and the receiver’s class set | Joins the summaries of every method the set allows. With no class known, every method of that name |
| `DESTROY`, signal handlers, `tie`, overloading | Marks where they could run | Treats each as a call that might happen there. Leaving this out makes types too narrow, and T2 would then compile wrong code |
| `*name = sub {...}` | If it happens at compile time, the package’s summary just has the new sub | At run time, the name may be any sub ever given to it |

**Glob assignment needs one correction to the call.** The assistant said that what relied on the package gets “redone”. A compiled program can’t redo its types while it runs. So for a run-time assignment, pass two has to allow for both the old and the new sub from the start. If the name is built at run time, as in `*{"${class}::$_"} = sub ...`, any sub in that package may be replaced.

**Narrowing after an escape** follows the same idea as TypeScript, which forgets a test inside a closure when the variable is reassigned. Yours can keep more, because the summary says which calls can run the writer.

### References, objects and patterns

I ran these on perl 5.38:

- **You’re right about objects and patterns.** A `class` object is `OBJECT` underneath and always blessed, and it can’t be reblessed. A pattern blessed into `Foo` still matches, and perl still knows it’s a pattern.
- **Kind and class as separate parts is right.** Matching asks for the kind, and method calls ask for the class.
- **The empty class set doesn’t work for “unblessed”.** Take a value that is a plain array or an array blessed into `Foo`. Its kind is array and its class set is `{Foo}`, and the plain case has vanished. So use `{none, Foo}`. An empty set should go on meaning “no such value”.
- **Blessing changes the thing, not the reference.** After `my $g = $h; bless $h, 'Late'`, `$g` is a `Late` too. So the class set belongs to the hash or array itself, and `bless` counts as a write to it.

### Types as a set of atoms

Chalk’s analysis works this way already: 25 kinds, one bit each, with places and classes kept apart. Your membership test is a good way to generate the table instead of writing it by hand. One rule matters: the atoms mustn’t overlap. Every Int also passes the test for Num and Str, so the atoms have to be the pieces, like “a Str that isn’t a Num”, and Str is several of them together.

The offline table covers what operators do. A constant in the source, like `"42"`, still has to be tested when it’s compiled.

## Rhei has its own design

Rhei is its own producer, a type checker inside perl, and runs both passes in one process. It shares the summary, the rule that a hole means “anything”, and perhaps the table of types and operators. It needs no wire and no functor. The details are in "Two-pass type checking for Rhei".

## What it replaces in the spec, and what it keeps

The bson session is working to `docs/specs/2026-12-29-flow-types-design.md`. This is how the two compare.

| In the spec | Under this design |
|---|---|
| Types are found after the producer; no analysis asks who made the graph | **Replaced.** Pass one runs in the producer. Pass two still doesn’t ask who made the graph |
| T2 finds no types itself | **Changed.** Pass two is the functor’s first step. Lowering still finds none |
| “The loop”: one worklist over the whole program | **Replaced** by scopes in order, small loops, and one loop over holes |
| “Places”: each read walks back through memory | **Replaced** by the table of last writes. Places and `ModSets` stay |
| “Calls”: a parameter is the join of all callers | **Kept for the body.** Each caller’s result can now differ |
| The wire doesn’t change | **Replaced.** It carries summaries and unions |
| True, False, infinity and not-a-number are private to Flow, a decision of yours | **Overturned**, if you agree below |
| Test nodes (Pi) as a separate pass, conversions as nodes, `CORE.tpm` as the data, whole numbers without a size limit, two compiled bodies not yet | **All kept** |
| “There is no limit on the time or the memory”, also yours | **Worth taking back.** It’s how a loop that costs 12 minutes got through |

### About 4,000 lines of `Flow.pm`

Most of the length is Perl’s rules and not the loop, so “overcomplicated” is only half fair. A rough split by reading it:

| Part | Lines | What happens |
|---|---|---|
| Operators, builtins, tests, matches, constants | about 500 | Kept, and called from both passes |
| Type sets, lists and test nodes, in their own files | about 870 | Kept |
| Places, reads, writes and arrays | about 1,800 | Rewritten around the table; the rules about what may alias what are kept |
| Arguments, results and closures | about 900 | Becomes the summary |
| The scan for overloading and `tie` | about 260 | Moves to the front |
| Worklist and wake-ups | about 80 | Dropped |

B::SoN needs its own copy of the first group, because it can’t load Chalk. It’s meant to move to C later, so the smaller that copy is, the better. That’s the reason to put as much as possible in the shared table.

## Stages that can each be tested

These start once the four speed fixes are in. Today’s analysis stays in place as the yardstick until stage 5, and no stage changes what T2 is given before then.

| Stage | Work | Passes when |
|---|---|---|
| 0. Count | On T2’s own graph, count the nodes that depend on a hole, and the holes | You have the number. It’s information: it tells you what to build first, not whether to build |
| 1. Types | One table of atoms, made by running perl; both repos can say `Int \| ArrayRef`; Chalk reads old and new wire | The table agrees with `CORE.tpm`, and each difference is explained |
| 2. Summaries, plain subs | B::SoN writes summaries for subs with no closures or recursion. Chalk ignores them | No summary is narrower than what perl returns when the sub is run |
| 3. The whole climb | Recursive groups, closures, classes and packages | The same, on every program that translates, with scopes visited in random order |
| 4. Pass two, off by default | Solve holes, stamp, compare with today’s analysis | No type in the 472 programs gets worse, and T2 loads itself in far less than today’s 851 s |
| 5. Switch | T2 uses the new types; the old loop is deleted | T2 compiles itself, and the build that checks every type at run time passes |
| 6. Chalk’s front end | The same pass one, once its graph has memory and captures | Both producers give the same summary for the same file |

### The 472 programs as the check

Each has marked lines with the type perl’s own behaviour demands. Today 106 of them are refused before any types are found, and there are lists of known differences: 28 wider than the paper says, 14 narrower and 18 that differ in another way.

- **The rule for a pass:** no mark gets wider than today, and none gets narrower unless perl agrees.
- **They can move as they are.** They look at final types, not at how the loop works.
- **Two checks need new meaning.** “Shuffle the worklist” becomes “shuffle the scopes”. “Give it a vaguer input” changes the graph after the producer is done, so pass one has to be able to run again on a finished graph. Build it that way from the start.
- **String ****`eval`**** and ****`AUTOLOAD`****:** only 9 of the 472 mention either, and 2 of those are refused already. Out of scope has to mean refused by name. Skipping them silently would leave wrong types.
- **They don’t test Chalk’s front end.** They all come through B::SoN.

## Decisions that are yours

**Decided on December 31: the order of work.** First the four speed fixes in today’s analysis, starting with the search for last writes. Then B::SoN gets this two-pass design. Then Chalk’s own front end is brought level with B::SoN, and pass one goes in there. Turning today’s analysis off isn’t possible, because the one before it is gone.

A note for that last step. You suggested running pass one in Chalk’s parser when an Earley set closes. A scope can be finished in a closed set and still belong to a reading that is thrown away later. So either wait until the parse has settled, or accept some wasted work and keep each reading’s results apart.

These are still open:

1. **Can the wire carry unions, and real booleans?** I’d say yes. Without that, pass one’s detail is lost on the way to T2. It overturns your decision to keep them private to Chalk.
2. **Is there a time limit?** I’d set one for T2 loading itself, in place of “no limit”. The number is yours.
3. **What happens to a program with string ****`eval`****, ****`AUTOLOAD`**** or a glob assignment at run time?** You said the first two are out of scope for now. I’d refuse them by name. For the glob, I’d allow for both subs.
4. **Should each caller get its own result type from the start?** I’d wait until stage 4 works with one result per sub, then add it.

## How it lines up with published work

You asked this on the call. The short answer: the climb is standard and well supported, and following changes to variables is where you go beyond the set-theoretic papers.

- **Castagna, Laurent and Nguyễn** infer [a function as several arrows](https://arxiv.org/pdf/2311.10426), by splitting its input where it tests a type. That is your summary for a sub. Their proof needs functions without side effects, so a Perl arrow has to carry what the sub reads and writes as well.
- **Laurent and Vitek** have since looked at [inference for imperative code](https://mlaurent.ovh/publications/type_inference_imp.pdf), which is the closest of that line to Perl.
- **Elixir** infers each function and [sharpens the caller’s types from the callee’s arrows](https://elixir-lang.org/blog/2026/11/10/inference-narrowing-reverse-arrows/). Its variables never change once a closure has them, so it has no pass two.
- **Flow, from Facebook,** does have changing variables. It [forgets what it knew after a call that may write them](https://arxiv.org/pdf/1708.08021). Your summaries let you forget less.
- **Pearce’s Whiley** lets [a variable’s type change at each assignment](https://whileydave.com/publications/pea13_vmcai/), as you do.
- **Semantic subtyping** says a type is a set of values. So do you, but you decide membership by how a value behaves and whether it survives a round trip. The set arithmetic carries over once the atoms don’t overlap. Their proofs don’t carry over by themselves.
- **Asking a sub for an answer per kind of caller** is [an old idea from Self](https://bibliography.selflanguage.org/cpa.html), and it’s what “found by asking” means above. The cap is there because [etylizer, a checker for Erlang, runs past five minutes on about 2% of functions](https://arxiv.org/pdf/2603.22032).

The companion doc, "Perl types paper beside Castagna and Elixir", has the longer comparison. The measurements and the case against today’s loop are in "Perl flow analysis: improve or rewrite".

### What this rests on

I read chalk, perl5-son and the types paper as they stood today, and the bson session’s profile. I didn’t run Chalk or B::SoN, because they need a newer perl than I have here. The line counts and the “new design” columns are my estimates.
