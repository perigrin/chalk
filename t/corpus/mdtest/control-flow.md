# Control Flow

Control-flow idioms: ternary select, if/else, while, foreach, postfix modifiers,
nested conditionals, and try/catch.

D6 (ternary / select) is the only idiom in this topic that is runtime-free
lowerable — it maps to an LLVM `select i1` instruction with no basic-block splits.
All other idioms require LLVM basic blocks, `br`, and either `phi` (D1-D5, D7) or
`landingpad` (D8) — none of which are in the current literal-arithmetic lowering
slice.

## D6 ternary (n>0 ? 1 : 2)

The ternary `$n > 0 ? 1 : 2` compiles to a NumGt comparison (producing a Boolean/i1)
fed into a TernaryExpr (LLVM `select i1`). No branches, no phi — the only
runtime-free control-flow idiom in this topic.

The named-SSA builder uses the 3-input form `TernaryExpr(%cond, %then, %else)`
to build the graph: `%cmp` is the NumGt (Boolean repr), `%c1`/`%c2` are the Int
branch constants, and `%tern` is the TernaryExpr (Int repr). The LLVM backend
lowers this to `select i1 %cmp, i64 1, i64 2`.

```perl
# source
use 5.42.0;
my $n = 5;
my $x = $n > 0 ? 1 : 2;
say($x);
```

```behavior
stdout: 1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%n    = Constant(5) :Int
%zero = Constant(0) :Int
%cmp  = NumGt(%n, %zero) :Boolean
%c1   = Constant(1) :Int
%c2   = Constant(2) :Int
%tern = TernaryExpr(%cmp, %c1, %c2) :Int
%xn   = Constant("$x") :Str
%vx   = VarDecl(%xn, %tern) :Int
%rx   = LexicalAccess(%vx, "$x") :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%rx : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D1 if/else

An if/else block requires two LLVM basic blocks (then/else branches) joined by a
phi node at the merge point. This structural pattern is not in the current
literal-arithmetic lowering slice.

```perl
# source
use 5.42.0;
my $n = 5;
my $x;
if ($n > 0) { $x = 1 } else { $x = 2 }
say($x);
```

```behavior
stdout: 1\n
return: Bool:1
context: scalar
```

```ir
%n     = Constant(5) :Int
%zero  = Constant(0) :Int
%cmp   = NumGt(%n, %zero) :Boolean
%xn    = Constant("$x") :Str
%vx    = VarDecl(%xn) :Int
%c1    = Constant(1) :Int
%c2    = Constant(2) :Int
%lhs1  = LexicalAccess(%vx, "$x") :Int
%as1   = Assign(%lhs1, %c1) :Int
%lhs2  = LexicalAccess(%vx, "$x") :Int
%as2   = Assign(%lhs2, %c2) :Int
%if    = If(%vx, %cmp)
%proj0 = Proj(%if, index: 0)
%proj1 = Proj(%if, index: 1)
%region = Region(%proj0, %proj1)
%rx    = LexicalAccess(%vx, "$x") :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%rx : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
branch_control: %proj0 -> %as1
branch_control: %proj1 -> %as2
control: %region -> %p
L: GREEN
```

## D1a void print in a true if arm

An if/else whose ARMS only `print` (no assignment, no value) is a void
statement-effect branch: each arm's `print` fires on its own control path and
nothing is merged into a value. The producer once collapsed such a branch to the
pad-rebind merge path — which merges nothing (a void print rebinds no pad slot),
leaving both Print nodes unpinned so NEITHER fired (a silent effect drop). The
fix routes the branch through the same real control flow an element/field-store
arm uses: an `If` with `Proj(true, 0)` / `Proj(false, 1)`, each arm walked on its
Proj so the `print` is control-dependent on it, and a `Region` merging the arms.
For `$c = 1` the TRUE arm is taken, so stdout is `a\n`; the block's trailing `1`
returns `Int:1`.

```perl
# source
use 5.42.0;
my $c = 1; if ($c) { print "a\n" } else { print "b\n" } say(1);
```

```behavior
stdout: a\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%sa = Constant("a\n") :Str
%pa = Print(%sa) :Boolean
%sb = Constant("b\n") :Str
%pb = Print(%sb) :Boolean
%c  = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%c : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D1b void print in a false if arm (else arm fires)

Bilateral to D1a: with `$c = 0` the FALSE (else) arm is taken, so its `print`
fires and stdout is `b\n`; the block's trailing `1` returns `Int:1`. The TRUE
arm's `print` is control-dependent on `Proj(true, 0)` and so emits nothing when
the guard is false — the two Print nodes are each pinned to their own arm's Proj,
proving the merge is genuine control flow and not a straight-line both-arms walk.

```perl
# source
use 5.42.0;
my $c = 0; if ($c) { print "a\n" } else { print "b\n" } say(1);
```

```behavior
stdout: b\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%sa = Constant("a\n") :Str
%pa = Print(%sa) :Boolean
%sb = Constant("b\n") :Str
%pb = Print(%sb) :Boolean
%c  = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%c : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D1c if/else with STRING-eq guard and print arms (t/base if.t shape)

The exact t/base/if.t idiom: a string-compare guard (`$x eq $x`) selecting which
arm's `print` fires. D1a/D1b used a numeric guard; here the guard is `StrEq`, and
the arm prints carry TAP-style text. With `$x = "t"`, `$x eq $x` is true, so the
TRUE arm prints `ok 1\n`; the FALSE arm's `not ok 1\n` is suppressed. The trailing
`1` keeps the if/else in VOID context (the shape the void-print control-flow fix
covers). Only ONE print fires — a both-arms straight-line walk would print both.
t/base/if.t is exactly two of these (an eq guard then an ne guard) and is the
first real Perl core test file to pass end-to-end through Chalk.

```perl
# source
use 5.42.0;
my $x = "t"; if ($x eq $x) { print "ok 1\n" } else { print "not ok 1\n" } say(1);
```

```behavior
stdout: ok 1\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%so = Constant("ok 1\n") :Str
%po = Print(%so) :Boolean
%sn = Constant("not ok 1\n") :Str
%pn = Print(%sn) :Boolean
%c  = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%c : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D1d if/else with STRING-ne guard, else arm fires (t/base if.t bilateral)

The second half of t/base/if.t: an `ne` guard whose ELSE arm fires. With
`$x ne $x` false, the ELSE arm prints `ok 2\n` and the TRUE arm's `not ok 2\n` is
suppressed — the guard's polarity flips which arm is taken vs D1c. Together D1c/D1d
are exactly t/base/if.t's two statements and prove each print is pinned to its own
arm's `Proj` (only the taken arm fires); the differing taken-arm makes a both-arms
regression visible in stdout. The trailing `1` keeps it void.

```perl
# source
use 5.42.0;
my $x = "t"; if ($x ne $x) { print "not ok 2\n" } else { print "ok 2\n" } say(1);
```

```behavior
stdout: ok 2\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%st = Constant("not ok 2\n") :Str
%pt = Print(%st) :Boolean
%se = Constant("ok 2\n") :Str
%pe = Print(%se) :Boolean
%c  = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%c : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D1e if/else arms sharing the SAME string constant (dominance: hoist GEP to entry)

Both arms print the SAME string literal (`"same\n"`), so the producer hash-conses
it to ONE Str Constant node. If the backend emitted its GEP branch-locally (in the
first arm it lowers), the sibling arm's use would not be dominated by that
definition — lli rejects with "Instruction does not dominate all uses". The Str
constant GEP is a pure pointer to a module global, so it is emitted in the ENTRY
block (which dominates every block), the same placement rule the Int/Boolean constant
cases use. This is a t/cmd/elsif.t blocker (its four `print "not ok N '$x'\n"` else
arms share substrings that hash-cons to shared Str constants across branches).

```perl
# source
use 5.42.0;
my $x = 1; if ($x == 1) { print "same\n" } else { print "same\n" } say(1);
```

```behavior
stdout: same\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%s  = Constant("same\n") :Str
%pt = Print(%s) :Boolean
%pe = Print(%s) :Boolean
%c  = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%c : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D1f if/else with EFFECTFUL arms merging a value (the merge Phi records its arms)

Every other if/else case in this corpus either merges a value with pure arms —
which the producer collapses to a `TernaryExpr`, no Phi at all (measured: `my $x
= $n > 0 ? 1 : 2` and a bare `if ($n > 0) { $x = 1 }` both emit `TernaryExpr`) —
or has arms that only `print` and merge nothing (D1a/D1b). Neither shape builds a
branch-merge `Phi`.

This case is the shape that does: each arm carries a `print` AND rebinds `$x`, so
the arms cannot collapse to a select and the merge is a real `Phi` over a
`Region`.

That matters beyond coverage. A `Phi`'s incoming values pair POSITIONALLY with
its arms, and Chalk had three miscompiles from getting that pairing wrong
(44d1fa8c, 9ce43cdd). The Phi now RECORDS which arm each value arrives from
(`predecessors`) instead of leaving the backend to search for it; the producer
emits it here (measured: `predecessors: [8, 11]`, the two Projs).

WHAT THIS CASE PINS, precisely: the behavior leg runs the source under perl and
lli and compares stdout, so the arms firing in the right order and the merge
selecting the right value ARE enforced, bilaterally with D1g. What it does NOT
pin is the `predecessors:` line itself — measured by mutation, both DELETING it
and SWAPPING it to `[%proj1, %proj0]` leave all three legs green. The invariant
leg runs TypedInvariant on the PRODUCER's graph, not on this spec block, and the
shape leg is a subset match that does not compare the field. So the line here is
documentation of the producer's real output, not an independently checked
contract. Verifying a spec-block Phi's pairing needs the invariant run over the
spec graph too, which is filed rather than assumed.

Note what the Region inputs are: `%pr_pos` and `%pr_neg`, the arms' PRINTS, not
the Projs. A Region input is the arm's LAST control node — the control-chain link
— so arm IDENTITY is a separate fact, which is exactly why `predecessors` has to
be recorded rather than derived by inspection.

```perl
# source
use 5.42.0;
my $n = 5;
my $x = 0;
if ($n > 0) { print "pos\n"; $x = 1 } else { print "neg\n"; $x = 2 }
print "$x\n";
```

```behavior
stdout: pos\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%n     = Constant(5) :Int
%zero  = Constant(0) :Int
%cmp   = NumGt(%n, %zero) :Boolean
%c1    = Constant(1) :Int
%c2    = Constant(2) :Int
%spos  = Constant("pos\n") :Str
%sneg  = Constant("neg\n") :Str
%if    = If(%start, %cmp)
%proj0 = Proj(%if, index: 0)
%proj1 = Proj(%if, index: 1)
%pr_pos = Print(%spos)
%pr_neg = Print(%sneg)
%region = Region(%pr_pos, %pr_neg)
%phi   = Phi(%c1, %c2, region: %region, predecessors: [%proj0, %proj1]) :Int
%co    = Coerce(%phi : Int -> Str) :Str
%nl    = Constant("\n") :Str
%cat   = Concat(%co, %nl) :Str
%p     = Print(%cat)
return %p
branch_control: %proj0 -> %pr_pos
branch_control: %proj1 -> %pr_neg
control: %region -> %p
L: GREEN
```

## D1g the same shape on the FALSE polarity (bilateral)

D1f with the guard failing, so the ELSE arm's print fires and the merge selects
the else value. The bilateral half matters here more than usual: a Phi wired to
the wrong arm produces plausible output on ONE polarity and is only detectable by
running both. That is precisely how 44d1fa8c and 9ce43cdd hid — each inverted the
arms, and each looked correct in one direction.

```perl
# source
use 5.42.0;
my $n = 0;
my $x = 0;
if ($n > 0) { print "pos\n"; $x = 1 } else { print "neg\n"; $x = 2 }
print "$x\n";
```

```behavior
stdout: neg\n2\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%zero  = Constant(0) :Int
%cmp   = NumGt(%zero, %zero) :Boolean
%c1    = Constant(1) :Int
%c2    = Constant(2) :Int
%spos  = Constant("pos\n") :Str
%sneg  = Constant("neg\n") :Str
%if    = If(%start, %cmp)
%proj0 = Proj(%if, index: 0)
%proj1 = Proj(%if, index: 1)
%pr_pos = Print(%spos)
%pr_neg = Print(%sneg)
%region = Region(%pr_pos, %pr_neg)
%phi   = Phi(%c1, %c2, region: %region, predecessors: [%proj0, %proj1]) :Int
%co    = Coerce(%phi : Int -> Str) :Str
%nl    = Constant("\n") :Str
%cat   = Concat(%co, %nl) :Str
%p     = Print(%cat)
return %p
branch_control: %proj0 -> %pr_pos
branch_control: %proj1 -> %pr_neg
control: %region -> %p
L: GREEN
```

## D1h a ONE-ARMED if whose arm both prints and rebinds (2b-3, refusal lifted)

D1f/D1g have two arms. This is the one-armed form: only the true arm exists, it
carries a `print` AND a rebind, and the false path falls straight through to the
merge. That combination — a void effect plus a value merge in the same arm — is
what the producer called "2b-3 mixed effect" and refused outright.

The refusal is lifted here. It was raised because the backend could not PLACE the
value-Phi: the arm's control chain ends on the **Print**, not on the Proj, so a
consumer looking for the arm's identity found an effect node instead. `f2971b5f`
placed the Phi and `9ce43cdd` taught the lookup to walk the control chain back to
the Proj — which is exactly this shape. Re-measured across 14 bilateral shapes
before lifting; all matched perl on stdout and exit status
(`docs/plans/2026-08-20-2b3-measured-defect-3-is-closed.md`).

Read the Region inputs: `%proj1` (the FALSE arm, a bare Proj — nothing happens on
it) and `%pr` (the TRUE arm's Print). One input is a Proj and the other is an
effect, in the same Region. That asymmetry is the whole difficulty, and it is why
arm identity has to be recorded rather than pattern-matched.

```perl
# source
use 5.42.0;
my $x = 5; my $n = 0;
if ($x > 3) { print "call\n"; $n = 5 }
print "n=$n\n";
```

```behavior
stdout: call\nn=5\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c5    = Constant(5) :Int
%c3    = Constant(3) :Int
%cmp   = NumGt(%c5, %c3) :Boolean
%if    = If(%start, %cmp)
%proj0 = Proj(%if, index: 0)
%proj1 = Proj(%if, index: 1)
%scall = Constant("call\n") :Str
%pr    = Print(%scall)
%region = Region(%proj1, %pr)
%phi   = Phi(%c0, %c5, region: %region, predecessors: [%proj1, %proj0]) :Int
%pfx   = Constant("n=") :Str
%co    = Coerce(%phi : Int -> Str) :Str
%cat1  = Concat(%pfx, %co) :Str
%nl    = Constant("\n") :Str
%cat2  = Concat(%cat1, %nl) :Str
%p     = Print(%cat2)
return %p
branch_control: %proj0 -> %pr
control: %region -> %p
L: GREEN
```

## D1i the same one-armed shape with the guard FALSE (bilateral)

D1h with the guard failing: the arm does not run, so nothing prints from it and
the merge selects the pre-branch value. The bilateral half is not optional here —
the defect this case pins was an INVERTED pairing, which produces plausible
output on one polarity and is only visible by running both. Both of Chalk's
earlier Phi-pairing miscompiles hid exactly that way.

```perl
# source
use 5.42.0;
my $x = 1; my $n = 0;
if ($x > 3) { print "call\n"; $n = 5 }
print "n=$n\n";
```

```behavior
stdout: n=0\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%c5    = Constant(5) :Int
%c3    = Constant(3) :Int
%cmp   = NumGt(%c1, %c3) :Boolean
%if    = If(%start, %cmp)
%proj0 = Proj(%if, index: 0)
%proj1 = Proj(%if, index: 1)
%scall = Constant("call\n") :Str
%pr    = Print(%scall)
%region = Region(%proj1, %pr)
%phi   = Phi(%c0, %c5, region: %region, predecessors: [%proj1, %proj0]) :Int
%pfx   = Constant("n=") :Str
%co    = Coerce(%phi : Int -> Str) :Str
%cat1  = Concat(%pfx, %co) :Str
%nl    = Constant("\n") :Str
%cat2  = Concat(%cat1, %nl) :Str
%p     = Print(%cat2)
return %p
branch_control: %proj0 -> %pr
control: %region -> %p
L: GREEN
```

## D1j a STRING rebind in a print-and-rebind arm (bilateral, true)

D1h merges an Int. This merges a Str, so the Phi and its coercion sit at a
different point in the repr lattice. Worth pinning separately: the arm shape is
identical but the merged representation is not, and a pairing bug that shows up
only for one repr would otherwise slip through.

```perl
# source
use 5.42.0;
my $x = 5; my $s = "no";
if ($x > 3) { print "call\n"; $s = "yes" }
print "s=$s\n";
```

```behavior
stdout: call\ns=yes\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%sno   = Constant("no") :Str
%syes  = Constant("yes") :Str
%c5    = Constant(5) :Int
%c3    = Constant(3) :Int
%cmp   = NumGt(%c5, %c3) :Boolean
%if    = If(%start, %cmp)
%proj0 = Proj(%if, index: 0)
%proj1 = Proj(%if, index: 1)
%scall = Constant("call\n") :Str
%pr    = Print(%scall)
%region = Region(%proj1, %pr)
%phi   = Phi(%sno, %syes, region: %region, predecessors: [%proj1, %proj0]) :Str
%pfx   = Constant("s=") :Str
%cat1  = Concat(%pfx, %phi) :Str
%nl    = Constant("\n") :Str
%cat2  = Concat(%cat1, %nl) :Str
%p     = Print(%cat2)
return %p
branch_control: %proj0 -> %pr
control: %region -> %p
L: GREEN
```

## D1k the Str rebind with the guard FALSE (bilateral)

```perl
# source
use 5.42.0;
my $x = 1; my $s = "no";
if ($x > 3) { print "call\n"; $s = "yes" }
print "s=$s\n";
```

```behavior
stdout: s=no\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%sno   = Constant("no") :Str
%syes  = Constant("yes") :Str
%c1    = Constant(1) :Int
%c3    = Constant(3) :Int
%cmp   = NumGt(%c1, %c3) :Boolean
%if    = If(%start, %cmp)
%proj0 = Proj(%if, index: 0)
%proj1 = Proj(%if, index: 1)
%scall = Constant("call\n") :Str
%pr    = Print(%scall)
%region = Region(%proj1, %pr)
%phi   = Phi(%sno, %syes, region: %region, predecessors: [%proj1, %proj0]) :Str
%pfx   = Constant("s=") :Str
%cat1  = Concat(%pfx, %phi) :Str
%nl    = Constant("\n") :Str
%cat2  = Concat(%cat1, %nl) :Str
%p     = Print(%cat2)
return %p
branch_control: %proj0 -> %pr
control: %region -> %p
L: GREEN
```

## D3f void print inside a loop body

A `print` as the sole statement of a `foreach` body is a per-iteration void
statement effect: it fires once per pass, control-pinned inside the loop, and the
loop's trailing `1` returns `Int:1`. For `1..2` the body runs twice, so stdout is
`x\nx\n`. (Unlike the if/else block, the loop body's control chain already
threads a void print — this case is a bilateral acceptance guard that the
loop-body effect path stays green alongside the if/else fix.)

```perl
# source
use 5.42.0;
for my $i (1..2) { print "x\n" } say(1);
```

```behavior
stdout: x\nx\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%sx = Constant("x\n") :Str
%px = Print(%sx) :Boolean
%c  = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%c : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D2 while loop

A while loop requires a back-edge in the control-flow graph: a header block with
a conditional branch, a body block, and a phi node for variables that change on
each iteration. None of these are in the current lowering slice.

```perl
# source
use 5.42.0;
my $n = 3;
my $s = 0;
while ($n > 0) { $s += $n; $n-- }
say($s);
```

```behavior
stdout: 6\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c3    = Constant(3) :Int
%c0a   = Constant(0) :Int
%c0b   = Constant(0) :Int
%one   = Constant(1) :Int
%nn    = Constant("$n") :Str
%sn    = Constant("$s") :Str
%vn    = VarDecl(%nn, %c3) :Int
%vs    = VarDecl(%sn, %c0a) :Int
%rn0   = LexicalAccess(%vn, "$n") :Int
%rs0   = LexicalAccess(%vs, "$s") :Int
%loop  = Loop(%vs)
%n_phi = Phi(%rn0, region: %loop) :Num
%s_phi = Phi(%rs0, region: %loop) :Num
%cmp   = NumGt(%n_phi, %c0b) :Boolean
%s_new = Add(%s_phi, %n_phi) :Num
%n_new = Subtract(%n_phi, %one) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %n_phi -> %n_new
loop_backedge: %s_phi -> %s_new
branch_control: %lp0 -> %n_new
branch_control: %lp0 -> %s_new
control: %start -> %p
L: GREEN
```

## D2b while loop with a body decoy comparison

The loop body contains its own comparison on the loop-carried variable (`$n >
-5`). A first-icmp-consumer-of-a-header-Phi heuristic could pick that decoy as
the loop condition and iterate one extra time (silent miscompile, RC2b C4). The
producer wires the header condition's control edge to the Loop
(`branch_control: %loop -> %cmp`), so the backend recovers it structurally
(`_lower_loop_condition` strategy 1) regardless of body comparisons.

```perl
# source
use 5.42.0;
my $n = 3;
my $s = 0;
while ($n > 0) { my $c = $n > -5; $s += $n; $n-- }
say($s);
```

```behavior
stdout: 6\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c3    = Constant(3) :Int
%c0a   = Constant(0) :Int
%c0b   = Constant(0) :Int
%one   = Constant(1) :Int
%nn    = Constant("$n") :Str
%sn    = Constant("$s") :Str
%vn    = VarDecl(%nn, %c3) :Int
%vs    = VarDecl(%sn, %c0a) :Int
%rn0   = LexicalAccess(%vn, "$n") :Int
%rs0   = LexicalAccess(%vs, "$s") :Int
%loop  = Loop(%vs)
%n_phi = Phi(%rn0, region: %loop) :Num
%s_phi = Phi(%rs0, region: %loop) :Num
%cmp   = NumGt(%n_phi, %c0b) :Boolean
%s_new = Add(%s_phi, %n_phi) :Num
%n_new = Subtract(%n_phi, %one) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %n_phi -> %n_new
loop_backedge: %s_phi -> %s_new
branch_control: %loop -> %cmp
branch_control: %lp0 -> %n_new
branch_control: %lp0 -> %s_new
control: %start -> %p
L: GREEN
```

## D2c while loop with a bare-truthiness header

A bare-scalar header (`while ($n)`) has no comparison -- the condition is the
loop-carried value's truthiness. The producer synthesizes an explicit
`NumNe($n, 0)` truthiness test and wires ITS control edge to the Loop, so the
backend still recovers an icmp condition structurally. Without this, the header
node is a Phi (not an icmp), the backend's strategy 1 skips it, and any body
comparison on the loop-carried value is picked as the exit test (silent
miscompile, e.g. `while ($n){ my $c=$n>2; ... }` returned 2 not 4).

```perl
# source
use 5.42.0;
my $n = 3;
my $s = 0;
while ($n) { $s += $n; $n-- }
say($s);
```

```behavior
stdout: 6\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c3    = Constant(3) :Int
%c0a   = Constant(0) :Int
%zero  = Constant(0) :Int
%one   = Constant(1) :Int
%nn    = Constant("$n") :Str
%sn    = Constant("$s") :Str
%vn    = VarDecl(%nn, %c3) :Int
%vs    = VarDecl(%sn, %c0a) :Int
%rn0   = LexicalAccess(%vn, "$n") :Int
%rs0   = LexicalAccess(%vs, "$s") :Int
%loop  = Loop(%vs)
%n_phi = Phi(%rn0, region: %loop) :Num
%s_phi = Phi(%rs0, region: %loop) :Num
%cmp   = NumNe(%n_phi, %zero) :Boolean
%s_new = Add(%s_phi, %n_phi) :Num
%n_new = Subtract(%n_phi, %one) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %n_phi -> %n_new
loop_backedge: %s_phi -> %s_new
branch_control: %loop -> %cmp
branch_control: %lp0 -> %n_new
branch_control: %lp0 -> %s_new
control: %start -> %p
L: GREEN
```

## D2d while loop whose CONDITION mutates a slot

Perl evaluates a `while` condition N+1 times: the final, FAILING evaluation still
applies its side effects. `while ($i-- > 0)` decrements `$i` on the failing pass
too, so the post-loop `$i` is `-1`, not the header Phi's exit value `0`. The
two-phase loop translation models the condition mutation as the header Phi's
back-edge (`Subtract($i_phi, 1)`); the post-loop read binds to that back-edge (the
value after the failing pass), NOT the Phi (its value on the pass that FAILED).
The backend lowers the condition-mutation back-edge in the loop header (where it
dominates the exit) so the post-loop use is well-formed. Was a producer GAP
("side-effecting loop condition not yet lowered"); now lowers to Int:-1.

```perl
# source
use 5.42.0;
my $i = 3;
while ($i-- > 0) { }
say($i);
```

```behavior
stdout: -1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c3    = Constant(3) :Int
%zero  = Constant(0) :Int
%one   = Constant(1) :Int
%in    = Constant("$i") :Str
%vi    = VarDecl(%in, %c3) :Int
%ri0   = LexicalAccess(%vi, "$i") :Int
%loop  = Loop(%vi)
%i_phi = Phi(%ri0, region: %loop) :Num
%cmp   = NumGt(%i_phi, %zero) :Boolean
%i_new = Subtract(%i_phi, %one) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%i_new : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
branch_control: %loop -> %cmp
control: %start -> %p
L: GREEN
```

## D2e postfix while whose CONDITION mutates a slot

The postfix form (`STMT while COND`) of a condition mutation. Perl runs the
`$n-- > 0` test N+1 times; the body `$t = $t + $n` accumulates only on the N
passing passes. `$n=3` gives passes with `$n` = 2, 1, 0 (the decremented values
the body reads), summing `$t` to `2+1+0 = 3`. The postfix path delegates to the
same two-phase loop translation at the `enter` scope op, so no pre-evaluation
leaks into the Phi inits (the `$n` Phi init stays 3). `$t` is body-mutated, so its
post-loop read takes its Phi; `$n` is condition-mutated (unused post-loop here).
Was a producer GAP; now lowers to Int:3.

```perl
# source
use 5.42.0;
my $n = 3;
my $t = 0;
$t = $t + $n while $n-- > 0;
say($t);
```

```behavior
stdout: 3\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c3    = Constant(3) :Int
%c0    = Constant(0) :Int
%zero  = Constant(0) :Int
%one   = Constant(1) :Int
%nn    = Constant("$n") :Str
%tn    = Constant("$t") :Str
%vn    = VarDecl(%nn, %c3) :Int
%vt    = VarDecl(%tn, %c0) :Int
%rn0   = LexicalAccess(%vn, "$n") :Int
%rt0   = LexicalAccess(%vt, "$t") :Int
%loop  = Loop(%vt)
%n_phi = Phi(%rn0, region: %loop) :Num
%t_phi = Phi(%rt0, region: %loop) :Num
%cmp   = NumGt(%n_phi, %zero) :Boolean
%t_new = Add(%t_phi, %n_phi) :Num
%n_new = Subtract(%n_phi, %one) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%t_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %n_phi -> %n_new
loop_backedge: %t_phi -> %t_new
branch_control: %loop -> %cmp
branch_control: %lp0 -> %t_new
control: %start -> %p
L: GREEN
```

## D3 foreach loop

A foreach over a range desugars to a counted loop: an induction variable, a
back-edge, and a phi node. Like while, this requires basic-block structure beyond
the current straight-line arithmetic slice.

```perl
# source
use 5.42.0;
my $s = 0;
foreach my $i (1..3) { $s += $i }
say($s);
```

```behavior
stdout: 6\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%c4    = Constant(4) :Int
%sn    = Constant("$s") :Str
%vs    = VarDecl(%sn, %c0) :Int
%rs0   = LexicalAccess(%vs, "$s") :Int
%loop  = Loop(%vs)
%i_phi = Phi(%c1, region: %loop) :Num
%s_phi = Phi(%rs0, region: %loop) :Num
%cmp   = NumGt(%c4, %i_phi) :Boolean
%s_new = Add(%s_phi, %i_phi) :Num
%i_new = Add(%i_phi, %c1) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
loop_backedge: %s_phi -> %s_new
branch_control: %lp0 -> %s_new
branch_control: %lp0 -> %i_new
control: %start -> %p
L: GREEN
```

## D3a foreach over a range with a runtime high bound

`for my $i (0..$n)` with a runtime `$n` desugars to the same counted loop as the
constant range (D3), but the continuation bound is computed at run time:
NumGt(Add($n, 1), i_phi) instead of a folded constant. This is the #1 Phase-5
lib/ blocker -- 28 real methods use `for (0..$#x)` / `for (0..$n)`. A runtime LOW
bound (`for my $i ($lo..$hi)`) still GAPs (loop-carried-stamp fixpoint). zhi
019f5da9.

```perl
# source
use 5.42.0;
my $n = 3;
my $s = 0;
for my $i (0..$n) { $s += $i }
say($s);
```

```behavior
stdout: 6\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%cn    = Constant(3) :Int
%bound = Add(%cn, %c1) :Num
%loop  = Loop(%c0)
%i_phi = Phi(%c0, region: %loop) :Num
%s_phi = Phi(%c0, region: %loop) :Num
%cmp   = NumGt(%bound, %i_phi) :Boolean
%s_new = Add(%s_phi, %i_phi) :Num
%i_new = Add(%i_phi, %c1) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
loop_backedge: %s_phi -> %s_new
control: %start -> %p
L: GREEN
```

## D3a2 array last-index $#a is length minus one

`$#a` is the array's LAST INDEX (length - 1), not its length: for a 3-element
array `$#a` is 2. The producer once modelled av2arylen as Length (a silent
off-by-one that made `for my $i (0..$#a)` run one extra iteration); it now emits
Subtract(Length, 1). zhi 019f5da9.

```perl
# source
use 5.42.0;
my @a = (10, 20, 30);
say($#a);
```

```behavior
stdout: 2\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c10   = Constant(10) :Int
%c20   = Constant(20) :Int
%c30   = Constant(30) :Int
%arr   = ArrayLiteral(%c10, %c20, %c30) :Array
%len   = Count(%arr) :Int
%c1    = Constant(1) :Int
%last  = Subtract(%len, %c1) :Num
%nl = Constant("\n") :Str
%co_p  = Coerce(%last : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D3e element-indexed loop accumulator

`for my $i (0..$#a) { $s += $a[$i] }` reads each element by its loop-carried
index and accumulates. This is the #2 real-lib loop pattern (after foreach-over-
array). Two bugs blocked it: (1) the body scout had no memory, so the element
read's Subscript had an undef memory input and crashed (masked by B::SoN as a
silent sub-drop); (2) the element read was unstamped, so the accumulator's
back-edge Add($s_phi, Subscript) was unstamped and the loop-carried-stamp check
refused it. Fixed by seeding the scout with a MemStart and stamping a
DYNAMIC-index rvalue element read with the container's element type (a LITERAL
index stays unstamped so the out-of-bounds -> Slot analysis still runs, ref R9).
zhi 019f5da9, 019f6198.

```perl
# source
use 5.42.0;
my @a = (10, 20, 30);
my $s = 0;
for my $i (0..$#a) { $s += $a[$i] }
say($s);
```

```behavior
stdout: 60\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c10   = Constant(10) :Int
%c20   = Constant(20) :Int
%c30   = Constant(30) :Int
%arr   = ArrayLiteral(%c10, %c20, %c30) :Array
%len   = Length(%arr) :Int
%c1    = Constant(1) :Int
%last  = Subtract(%len, %c1) :Num
%bound = Add(%last, %c1) :Num
%c0    = Constant(0) :Int
%loop  = Loop(%c0)
%i_phi = Phi(%c0, region: %loop) :Num
%s_phi = Phi(%c0, region: %loop) :Num
%cmp   = NumGt(%bound, %i_phi) :Boolean
%elem  = Subscript(%arr, %i_phi) :Maybe[Int]
%elem_n = Coerce(%elem : Maybe[Int] -> Num) :Num
%s_new = Add(%s_phi, %elem_n) :Num
%i_new = Add(%i_phi, %c1) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
loop_backedge: %s_phi -> %s_new
control: %start -> %p
L: GREEN
```

`Maybe[Int]` is wider than need be: the flow analysis does not yet see that
`0..$#a` stays inside `@a`.

## D3b foreach over a lexical array

A foreach over an ARRAY (not a range) iterates each element in turn. `for` and
`foreach` are aliases -- the same `enteriter` optree -- and both spellings lower
identically. With @a = (10, 20, 30) the loop sums to 60. Unlike the range form
(D3, counted 1..N with synthesized bounds), an array foreach iterates the array's
own elements: the loop is bounded by the array length and the induction variable
reads element[i] each pass. This is the iteration primitive real lib/ methods use
(`for my $input ($self->inputs->@*) { ... }`).

```perl
# source
use 5.42.0;
my @a = (10, 20, 30);
my $s = 0;
for my $x (@a) { $s += $x }
say($s);
```

```behavior
stdout: 60\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c10   = Constant(10) :Int
%c20   = Constant(20) :Int
%c30   = Constant(30) :Int
%arr   = ArrayLiteral(%c10, %c20, %c30) :Array
%len   = Length(%arr) :Int
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%loop  = Loop(%c0)
%i_phi = Phi(%c0, region: %loop) :Num
%s_phi = Phi(%c0, region: %loop) :Num
%cmp   = NumGt(%len, %i_phi) :Boolean
%elem  = Subscript(%arr, %i_phi) :Int
%s_new = Add(%s_phi, %elem) :Num
%i_new = Add(%i_phi, %c1) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
loop_backedge: %s_phi -> %s_new
control: %start -> %p
L: GREEN
```

## D3c array is intact after a foreach reads it

A foreach reads @a but does not mutate it, so `scalar @a` after the loop is
still 3. The loop's element reads (Subscript over the array) must not be treated
as an array mutation. An earlier over-conservative heuristic
(`_is_arith_over_element`) flagged the accumulator `Add($s, arr[i])` as a
possible element read-modify-write (`$a[i] += x`) and spuriously GAPped the read
whenever the accumulator's value was dead (here the sub returns `scalar @a`, not
$s). The heuristic now also requires the arith result to feed an element STORE
before treating it as an RMW, so a scalar accumulator over array elements lowers.
zhi 019f5da9.

```perl
# source
use 5.42.0;
my @a = (2, 4, 6);
my $s = 0;
for my $x (@a) { $s += $x }
say(scalar @a);
```

```behavior
stdout: 3\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c2    = Constant(2) :Int
%c4    = Constant(4) :Int
%c6    = Constant(6) :Int
%arr   = ArrayLiteral(%c2, %c4, %c6) :Array
%len   = Count(%arr) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%len : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D3d foreach body that writes the iterator GAPs (aliasing)

In Perl `for my $x (@a)` ALIASES $x to each element, so a body write `$x = ...`
mutates @a in place: `for my $x (@a) { $x = $x + 1 } $a[0]` returns 11, not 10.
This lowering binds $x to a READ-ONLY element copy (Subscript(arr, i)), so a
write to $x would not propagate back to @a -- a silent miscompile. The producer
GAPs a foreach body that assigns its iterator loudly instead. Flip to `L: GREEN`
when the aliasing write-back is modeled. zhi 019f5da9.

```perl
# source
my @a = (10, 20);
for my $x (@a) { $x = $x + 1 }
$a[0]
```

```behavior
return: 11
context: scalar
```

```ir
%c10   = Constant(10) :Int
%c11   = Constant(11) :Int
return %c11
L: GAP(foreach body writes the iterator: aliasing write-back to the array not modeled)
```

## D4 postfix if

A postfix `EXPR if COND` is syntactic sugar for a single-branch conditional: the
expression runs only when the condition is true. Lowering requires a conditional
branch and a merge block with a phi for the variable being written.

```perl
# source
use 5.42.0;
my $n = 5;
my $x = 0;
$x = 1 if $n > 0;
say($x);
```

```behavior
stdout: 1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%n     = Constant(5) :Int
%zero  = Constant(0) :Int
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%xn    = Constant("$x") :Str
%vx    = VarDecl(%xn, %c0) :Int
%cmp   = NumGt(%n, %zero) :Boolean
%lhs   = LexicalAccess(%vx, "$x") :Int
%as    = Assign(%lhs, %c1) :Int
%if    = If(%vx, %cmp)
%proj0 = Proj(%if, index: 0)
%proj1 = Proj(%if, index: 1)
%region = Region(%proj0, %proj1)
%rx    = LexicalAccess(%vx, "$x") :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%rx : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
branch_control: %proj0 -> %as
control: %start -> %p
L: GREEN
```

## D5 postfix while

A postfix `EXPR while COND` is a pre-test statement-modifier while loop: the
condition is checked first, and the body executes only when it is true. Requires
a loop header block, a conditional branch, and phi nodes for induction variables.
Note: `$s += $n-- while $n > 0` with `$n=0` gives `$s=0` (body runs zero times),
confirming the pre-test semantics. A true do-while is only `do{...}while(COND)`.

```perl
# source
use 5.42.0;
my $n = 3;
my $s = 0;
$s += $n-- while $n > 0;
say($s);
```

```behavior
stdout: 6\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c3    = Constant(3) :Int
%c0a   = Constant(0) :Int
%c0b   = Constant(0) :Int
%one   = Constant(1) :Int
%nn    = Constant("$n") :Str
%sn    = Constant("$s") :Str
%vn    = VarDecl(%nn, %c3) :Int
%vs    = VarDecl(%sn, %c0a) :Int
%rn0   = LexicalAccess(%vn, "$n") :Int
%rs0   = LexicalAccess(%vs, "$s") :Int
%loop  = Loop(%vs)
%n_phi = Phi(%rn0, region: %loop) :Num
%s_phi = Phi(%rs0, region: %loop) :Num
%cmp   = NumGt(%n_phi, %c0b) :Boolean
%s_new = Add(%s_phi, %n_phi) :Num
%n_new = Subtract(%n_phi, %one) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %n_phi -> %n_new
loop_backedge: %s_phi -> %s_new
branch_control: %lp0 -> %n_new
branch_control: %lp0 -> %s_new
control: %start -> %p
L: GREEN
```

## D7 nested if

Nested conditionals produce a tree of basic blocks: each if/else level adds
a conditional branch pair and a join phi. The depth of nesting multiplies the
number of blocks required.

```perl
# source
use 5.42.0;
my $n = 5;
my $x;
if ($n > 0) { if ($n > 3) { $x = 3 } else { $x = 1 } } else { $x = 0 }
say($x);
```

```behavior
stdout: 3\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%n        = Constant(5) :Int
%zero     = Constant(0) :Int
%three    = Constant(3) :Int
%c3val    = Constant(3) :Int
%c1val    = Constant(1) :Int
%c0val    = Constant(0) :Int
%xn       = Constant("$x") :Str
%vx       = VarDecl(%xn) :Int
%cmp_out  = NumGt(%n, %zero) :Boolean
%cmp_in   = NumGt(%n, %three) :Boolean
%lhs3     = LexicalAccess(%vx, "$x") :Int
%as3      = Assign(%lhs3, %c3val) :Int
%lhs1     = LexicalAccess(%vx, "$x") :Int
%as1      = Assign(%lhs1, %c1val) :Int
%lhs0     = LexicalAccess(%vx, "$x") :Int
%as0      = Assign(%lhs0, %c0val) :Int
%inner_if    = If(%vx, %cmp_in)
%inner_p0    = Proj(%inner_if, index: 0)
%inner_p1    = Proj(%inner_if, index: 1)
%inner_reg   = Region(%inner_p0, %inner_p1)
%outer_if    = If(%vx, %cmp_out)
%outer_p0    = Proj(%outer_if, index: 0)
%outer_p1    = Proj(%outer_if, index: 1)
%outer_reg   = Region(%outer_p0, %outer_p1)
%rx          = LexicalAccess(%vx, "$x") :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%rx : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
branch_control: %outer_p0 -> %inner_if
branch_control: %inner_p0 -> %as3
branch_control: %inner_p1 -> %as1
branch_control: %outer_p1 -> %as0
control: %start -> %p
L: GREEN
```

## D9 nested if runtime-false inner condition

Nested conditionals with a runtime-FALSE inner condition expose the phi-arm
miscompile (B1): the outer merge phi must arm with the INNER MERGE PHI result
(the value live at the exit of the outer-then branch), not the raw inner-then
assignment value. With n=2, the outer condition (2>0) is true, but the inner
condition (2>3) is false, so x=1 via the inner-else path. lli must agree with perl.

This case differs from D7 (which uses n=5, making the inner condition statically
true and letting lli constant-fold the wrong phi arm away).

```perl
# source
use 5.42.0;
my $n = 2;
my $x = 0;
if ($n > 0) { if ($n > 3) { $x = 3 } else { $x = 1 } } else { $x = 0 }
say($x);
```

```behavior
stdout: 1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%cn   = Constant(2) :Int
%zero = Constant(0) :Int
%c0   = Constant(0) :Int
%c1   = Constant(1) :Int
%c3   = Constant(3) :Int
%c3v  = Constant(3) :Int
%nn   = Constant("$n") :Str
%vn   = VarDecl(%nn, %cn) :Int
%rn   = LexicalAccess(%vn, "$n") :Int
%xn   = Constant("$x") :Str
%vx   = VarDecl(%xn, %c0) :Int
%cmp_out = NumGt(%rn, %zero) :Boolean
%cmp_in  = NumGt(%rn, %c3) :Boolean
%lhs3 = LexicalAccess(%vx, "$x") :Int
%as3  = Assign(%lhs3, %c3v) :Int
%lhs1 = LexicalAccess(%vx, "$x") :Int
%as1  = Assign(%lhs1, %c1) :Int
%lhs0 = LexicalAccess(%vx, "$x") :Int
%as0  = Assign(%lhs0, %c0) :Int
%inner_if  = If(%vx, %cmp_in)
%inner_p0  = Proj(%inner_if, index: 0)
%inner_p1  = Proj(%inner_if, index: 1)
%inner_reg = Region(%inner_p0, %inner_p1)
%outer_if  = If(%vx, %cmp_out)
%outer_p0  = Proj(%outer_if, index: 0)
%outer_p1  = Proj(%outer_if, index: 1)
%outer_reg = Region(%outer_p0, %outer_p1)
%rx   = LexicalAccess(%vx, "$x") :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%rx : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
branch_control: %outer_p0 -> %inner_if
branch_control: %inner_p0 -> %as3
branch_control: %inner_p1 -> %as1
branch_control: %outer_p1 -> %as0
control: %start -> %p
L: GREEN
```

## D8 try/catch

Exception handling requires an LLVM `landingpad` instruction, a personality
function, and an unwind edge from the try block to the catch block. This goes
beyond the integer-arithmetic lowering slice and requires C++ exception-handling
ABI integration.

```perl
# source
my $x = 0;
try { $x = 1 } catch ($e) { $x = 2 }
$x
```

```behavior
return: 1
context: scalar
```

```ir
L: GAP(needs LLVM landingpad + personality function for exception unwind)
```

## D8b try/catch whose body carries a statement effect (control_in-membership pin)

Bilateral to D8 on the PRODUCER side: this pins what B::SoN actually emits for
try/catch with a body statement effect (a `print`), measured directly (not
guessed). The producer has a registered `TryCatch` node TYPE
(`SoN::IR::Node::TryCatch`, `operation() => 'TryCatch'`) but
`SoN::FromOptree.pm`'s `entertrycatch` handler never constructs one — it
desugars try/catch into the SAME shared-control-merge shape an if/else uses:
it walks the try body and the catch body on separate snapshots, then calls
`$try_sim->merge($catch_sim, $factory)`, producing a `Region` merging the two
bodies and a `Phi` over their residual values. The try body's `print` becomes
a real `Print` node threaded on the `Region`'s control input (`control_in: 0`
i.e. `Start` — the try body is walked first, so its `Print` sits directly on
`Start`); the merged `Phi` selects between the try-arm's `$x=1` and the
catch-arm's `$x=2`. No `If`/`Proj` pair exists anywhere in the graph, because
this merge is exception-based, not condition-based — there is no runtime test
to route through `_process_if_node`.

That absence is exactly what GAPs it: the LLVM backend's `lower_value` walks a
`Phi` by first requiring its `region`'s driving `If`/`Loop` structure to have
been processed via `process_control_node` (`_process_if_node` /
`_process_loop_node`), which is the ONLY place `Phi` bookkeeping is set up.
A `Region` built by a try/catch merge (not an If/Loop) never goes through
`_process_if_node`, so its `Phi` is read cold and the backend refuses loudly
— measured directly against `Chalk::Target::LLVM->lower`, not inferred.

```perl
# source
use feature "try";
no warnings "experimental::try";
my $x = 0;
try { print "in\n"; $x = 1 } catch ($e) { $x = 2 }
$x
```

```behavior
stdout: in
return: 1
context: scalar
```

```ir
# Measured shape (B::SoN, perl5-son pu): no TryCatch node is ever built --
# entertrycatch desugars directly to a Region merge, the same shared-control
# shape an if/else uses. TryCatch node line kept in prose only: see above.
#
# THE REGION HAS NO HEAD, and that is what this case pins. An if/else Region
# is owned by an If; this one is owned by nothing, because there is no runtime
# test to branch on. The backend's control-chain walk asked every Region for
# its head and ABANDONED THE CHAIN when there was none -- so the try body's
# Print was dropped and the program emitted an empty main(), printing nothing
# where perl prints `in`. A silent wrong answer, hidden behind this case's own
# `L: GAP` declaration until the gate started executing declared GAPs.
%start = Start()
%msg   = Constant("in\n") :Str
%pr    = Print(%msg)
%merge = Region(%pr, %start)
return %pr
L: GREEN
```

## D10 do-block value

A `do { ... }` block evaluates its statements and yields the value of its last
expression (`my $x = do { my $t = 5; $t + 1 }` binds $x to 6). B::SoN walks the
do-block's enter/leave scope and the SSA construction folds the intermediate
`my $t = 5` binding into the final expression, so the graph is just the value
computation. (The M20 "Do IR node + DoBlock grammar" was the pre-B::SoN Chalk
grammar plan; the B::SoN optree walker supersedes it — do-blocks lower directly.)

```perl
# source
use 5.42.0;
my $x = do { my $t = 5; $t + 1 };
say($x);
```

```behavior
stdout: 6\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%five = Constant(5) :Int
%one  = Constant(1) :Int
%sum  = Add(%five, %one) :Num
%nl = Constant("\n") :Str
%co_p  = Coerce(%sum : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## T1 list-context ternary (t/base blocker: print $c ? "y" : "n")

The dominant t/base assertion idiom `print $cond ? "ok N\n" : "not ok N\n"` — a
ternary in LIST context as a print arg. Each arm produces exactly ONE value (a
single string), so the ternary lowers to a `TernaryExpr(%cond, %y, %n)` selecting
the printed string — the same select shape as a scalar-context ternary. A
list-context ternary whose arm produces a genuine multi-element list
(`$c ? (1,2) : (3,4)`) still GAPs.

```perl
# source
use 5.42.0;
my $c = 1;
print $c ? "y\n" : "n\n";
say(1);
```

```behavior
stdout: y1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c    = Constant(1) :Int
%y    = Constant("y\n") :Str
%n    = Constant("n\n") :Str
%tern = TernaryExpr(%c, %y, %n) :Str
%p    = Print(%tern) :Boolean
%one  = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%one : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## T2 die inside a branch arm (t/base blocker: rs.t/term.t)

A `die` statement inside an if/else arm — the rs.t / term.t blocker. A `die` is a
runtime-free abort: the die arm becomes a control path that does NOT merge a value
(it aborts via `exit(255)` + `unreachable`), so the `Region` merging the arms sees
only the LIVE (non-die) arm. For `$c = 0` the `die` arm is NOT taken, so the `else`
arm's `1` is returned; the `die` arm's `Unwind` is control-dependent on
`Proj(true, 0)` and never fires. The producer routes the branch through the same
real control flow a void-print arm uses (`If` + `Proj` + `Region`), building the
`Unwind` on the die arm's `Proj`; the LLVM backend lowers `Unwind` to `exit(255)`
+ `unreachable`, so the merge's die predecessor is dead and the live value
dominates.

Migrated by hand: the transform declines this shape, correctly — the last line
ends with a `}` closing a real BLOCK, so there is no trailing value expression
to wrap. The value lives inside the else arm, so the `say` goes there.

```perl
# source
use 5.42.0;
my $c = 0;
if ($c) { die "boom\n" } else { say(1) }
```

```behavior
stdout: 1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%boom = Constant("boom\n") :Str
%uw   = Unwind(%boom)
%one  = Constant(1) :Int
%nl   = Constant("\n") :Str
%co_p    = Coerce(%one : Int -> Str) :Str
%p    = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## T2b die inside the TAKEN branch arm (bilateral abort proof)

Bilateral to T2: with `$c = 1` the `die` arm IS taken, so the program ABORTS
(`exit(255)` + `unreachable`) rather than returning the else arm's `42`. This is
the load-bearing correctness property of die-in-arm lowering: a TAKEN die must
abort, NEVER silently return the untaken arm's value. Verified out-of-band: the
lowered `.ll` reaches `if.then.1: call void @exit(i32 255); unreachable`, and
`lli` exits 255 with no stdout (it does NOT print `Int:42`).

This case is a corpus-declared GAP because the triple-contract harness compares
lli's stdout against the perl oracle for EQUALITY: a taken die makes both the
oracle (`die "boom\n"` kills the perl script) and lli (exit 255) abort, so there
is no equal value to assert — `run_through_bson` returns the `lli exited 255`
error, not a matchable result. The abort is proven by T2's not-taken GREEN
(the die arm's `Unwind` lowers) plus the out-of-band abort check above; asserting
a non-zero exit as a behavior match would require a distinct abort-oracle path
the harness does not model.

```perl
# source
my $c = 1;
if ($c) { die "boom\n" } else { 42 }
```

```behavior
return: 42
context: scalar
```

```ir
L: GAP(taken die aborts (lli exits 255); the equality harness cannot assert an abort against the perl die-oracle — proven out-of-band, see T2b prose)
```

## T2c Unwind reached ONLY via a `control_in` edge (walk-order clause-4 pin)

T2/T2b's `die` sits inside an if/else ARM, so its `Unwind` is one of the merge
`Region`'s `inputs[]` — reachable by the ordinary inputs-DFS walk
(`_all_nodes_topo` clause 1: consumer-edge/inputs membership). This case pins
the OTHER walk-order clause the `_all_nodes_topo` post-pass exists for:
clause 4, "a node whose control predecessor is missing" — a node reachable
ONLY by walking `control_in` BACKWARD from an already-reachable node, never
via anyone's `inputs[]` array.

A mainline (not-inside-an-if-arm) `die` produces exactly that shape: B::SoN's
generic `_step` dispatch (not the if/else arm handler) builds the `Unwind` via
`$sim->set_control($unwind)` and continues the walk — so the following
`Return`'s `control_in` points at the `Unwind` directly, and `Unwind` never
appears in `Return`'s (or anyone's) `inputs[]`. Measured directly:

```perl
# source
my $x = 1;
die "boom\n";
$x
```

```behavior
return: 1
context: scalar
```

Perl's own oracle for this source aborts (exit 255, stderr `boom`), matching
T2/T2b's die semantics — a `die` always aborts regardless of which control
shape carries it. The `behavior` block above declares the fall-through-would-be
value only as a shape reference for the `ir` block's Return operand; it is
NOT a claim that the program returns 1 (it does not — `_run_expr_under_perl`
would report the perl oracle's exit-255 abort here, same as T2b's declared
GAP reason).

```ir
# Measured shape (B::SoN, perl5-son pu): Unwind's own inputs are [Start, msg]
# (NOT a branch Proj) and it is never any other node's inputs[] member --
# Return's control_in points at it directly. This is the clause-4 shape
# _all_nodes_topo's backward control_in walk exists to recover.
%one  = Constant(1) :Int
%boom = Constant("boom\n") :Str
%uw   = Unwind(%boom)
control: %uw
return %one
L: GAP(harness limitation only -- the BACKEND IS CORRECT as of zhi 019fbf8d. A mainline die now aborts: process_control_node gained an Unwind arm, so an Unwind reached only via Return.control_in emits `call @exit(i32 255)` like the If-arm path (measured after the fix: lli exit 255 == perl oracle exit 255 "boom"; before it was a SILENT MISCOMPILE, lli exit 0 "Int:1"). This stays declared for exactly T2b's reason: the equality harness cannot assert a process abort against the perl die-oracle. The real regression lock lives in t/bootstrap/ir/llvm-mainline-die.t, which asserts the abort is emitted exactly once and is idempotent per Unwind node -- proven RED by disabling the Unwind arm)
```

## T3 cond_expr inside a loop body (t/base blocker: translate.t)

A ternary (cond_expr) used inside a while-loop body — the translate.t blocker.
The loop body walker dispatches a `cond_expr` to the shared `_handle_cond_expr`
(the same select construction the main walk uses) instead of GAPping, so the
body's `$i > 1 ? 10 : 1` lowers to a `TernaryExpr` feeding the `$s` accumulator's
back-edge Add. Sums `10 + 1 + 1 = 12` over the three passes ($i = 0, 1, 2).

```perl
# source
use 5.42.0;
my $i = 0;
my $s = 0;
while ($i < 3) { $s += ($i > 1 ? 10 : 1); $i++ }
say($s);
```

```behavior
stdout: 12\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0i   = Constant(0) :Int
%c0s   = Constant(0) :Int
%c3    = Constant(3) :Int
%c1    = Constant(1) :Int
%c10   = Constant(10) :Int
%one   = Constant(1) :Int
%in    = Constant("$i") :Str
%sn    = Constant("$s") :Str
%vi    = VarDecl(%in, %c0i) :Int
%vs    = VarDecl(%sn, %c0s) :Int
%ri0   = LexicalAccess(%vi, "$i") :Int
%rs0   = LexicalAccess(%vs, "$s") :Int
%loop  = Loop(%vs)
%i_phi = Phi(%ri0, region: %loop) :Num
%s_phi = Phi(%rs0, region: %loop) :Num
%cmp   = NumLt(%i_phi, %c3) :Boolean
%gt    = NumGt(%i_phi, %c1) :Boolean
%tern  = TernaryExpr(%gt, %c10, %one) :Int
%s_new = Add(%s_phi, %tern) :Num
%i_new = Add(%i_phi, %one) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
loop_backedge: %s_phi -> %s_new
branch_control: %loop -> %cmp
control: %start -> %p
L: GREEN
```

## T4 loop control (last) inside a loop body (t/base blocker: while.t)

A `last if COND` at the head of a headless `while (1)` body — the while.t
blocker. The `1` header folds away, so this conditional break IS the loop's
continuation, negated: the loop runs while NOT COND. The producer hoists the
`last`'s guard (`$i >= 3`, a NumGe) into the loop's continuation condition by
negating the comparison (NumLt over the same operands, wired to the Loop as its
control edge) and continues the body walk on the false (continue) arm. The result
is the ordinary single-exit Loop/Phi/Proj/Region shape the backend already
lowers — no new multi-exit loop model. Loop runs `$i` = 0,1,2 accumulating `$s` =
0+1+2 = 3, then the negated header `$i < 3` fails at `$i` = 3. Was a producer GAP
("loop control (last) inside a loop body not yet lowered"); now lowers to Int:3.

```perl
# source
use 5.42.0;
my $i = 0;
my $s = 0;
while (1) { last if $i >= 3; $s += $i; $i++ }
say($s);
```

```behavior
stdout: 3\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%c3    = Constant(3) :Int
%loop  = Loop(%start)
%s_phi = Phi(%c0, region: %loop) :Num
%i_phi = Phi(%c0, region: %loop) :Num
%cmp   = NumLt(%i_phi, %c3) :Boolean
%s_new = Add(%s_phi, %i_phi) :Num
%i_new = Add(%i_phi, %c1) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
loop_backedge: %s_phi -> %s_new
branch_control: %loop -> %cmp
control: %start -> %p
L: GREEN
```

## T4b last with an equality guard (bilateral: negation over NumEq, distinct count)

Bilateral against T4: the `last if` guard is an EQUALITY (`$i == 4`, a NumEq),
so the negated continuation is a NumNe over the SAME operands — proving the
producer's comparison-negation table covers more than the NumGe/NumLt pair. The
distinct exit value (4, not 3) makes the iteration count itself the check: the
loop runs `$i` = 0,1,2,3 (four passes) accumulating `$s` = 0+1+2+3 = 6, then the
negated header `$i != 4` fails at `$i` = 4. A wrong negation (or an off-by-one in
where the exit fires) would give a different sum, so the value pins that the
`last` takes effect at the correct control point — before the fifth `$s += $i`.

```perl
# source
use 5.42.0;
my $i = 0;
my $s = 0;
while (1) { last if $i == 4; $s += $i; $i++ }
say($s);
```

```behavior
stdout: 6\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%c4    = Constant(4) :Int
%loop  = Loop(%start)
%s_phi = Phi(%c0, region: %loop) :Num
%i_phi = Phi(%c0, region: %loop) :Num
%cmp   = NumNe(%i_phi, %c4) :Boolean
%s_new = Add(%s_phi, %i_phi) :Num
%i_new = Add(%i_phi, %c1) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
loop_backedge: %s_phi -> %s_new
branch_control: %loop -> %cmp
control: %start -> %p
L: GREEN
```

## T4c last not at the head of a loop body (loud GAP: bottom/mid-loop exit)

A `last if COND` that is NOT the first body statement (`BODY; last if C`) is a
bottom/mid-loop exit, not a header continuation. Hoisting its check to the loop
top would reorder the exit test ahead of the statements that ran before it in
source order — a miscompile. The producer refuses loudly instead. Flip to GREEN
only when a genuine multi-exit loop model (a mid-body break edge to the loop
exit, distinct from the header continuation) is built.

```perl
# source
my $i = 0;
my $s = 0;
while (1) { $s += 10; last if $i >= 2; $i++ }
$s
```

```behavior
return: 30
context: scalar
```

```ir
L: GAP(last not at the head of a loop body not yet lowered)
```

## T4d mid-body `last` in a CONDITIONAL loop, slot read post-loop (multi-exit merge)

The multi-exit value merge: a `while (COND) { STMT; last if D }` where a slot
rebound BEFORE the mid-body `last` is READ AFTER the loop. The loop exits via TWO
paths — the header-false edge (COND fails) OR the mid-body break (D true) — which
disagree on the slot's value, so the exit block needs a real Phi over
[header-Phi-value (header-false path), break-point value (break path)].

`$x` counts up from 0; the guard `$x < 100` never fails first, so the loop exits
via the `last if $x == 3` break at `$x` = 3. The post-loop `$x` reads the exit
Phi, whose break arm carries the break-point value (3). Was a loud backend GAP
("loop-exit Region has N LIVE Phi consumer(s) ... multi-exit value merge"); now
the exit block emits `phi [header-Phi, %header], [break-value, %break-block]`.

Bilateral coverage note: the SAME loop shape with the break NOT taken (`while
($x < 3){ $x=$x+1; last if $x==99 }`) exits via the header-false edge at `$x` = 3
— the exit Phi's header arm — also 3, proving both arms feed the merge correctly.

```perl
# source
use 5.42.0;
my $x = 0; while ($x < 100) { $x = $x + 1; last if $x == 3; } say($x);
```

```behavior
stdout: 3\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%c3    = Constant(3) :Int
%c100  = Constant(100) :Int
%loop  = Loop(%start)
%x_phi = Phi(%c0, region: %loop) :Num
%hcond = NumLt(%x_phi, %c100) :Boolean
%x_new = Add(%x_phi, %c1) :Num
%bcond = NumEq(%x_new, %c3) :Boolean
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%if    = If(%lp0, %bcond)
%brk   = Proj(%if, index: 0)
%xexit = Phi(%x_phi, %x_new, region: %loop) :Num
%lreg  = Region(%lp1, %brk)
%nl = Constant("\n") :Str
%co_p  = Coerce(%xexit : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %x_phi -> %x_new
branch_control: %loop -> %hcond
control: %start -> %p
L: GREEN
```

## T5 direct no-arg named-sub call (t/ near-miss — simple form GREEN)

A direct call to a named sub with no args. The SIMPLE form already lowers (the
callee is resolved and inlined). The t/ files hit the HARDER variant — a call to
`main::is` (Test::More) with no resolvable callee graph, or an arg-passing call —
which still GAPs. This case locks the working simple form.

```perl
# source
use 5.42.0;
sub helper { 42 }
my $x = helper();
say($x);
```

```behavior
stdout: 42\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%call   = Call(dispatch_kind: "direct", name: "main::helper") :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%call : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## T6 mid-body last (t/ blocker: last NOT at the head of a loop body)

Round 1 (T4) handled a HEAD-of-body `last if` (hoistable as a negated loop header).
A `last` deeper in the body (`BODY; last if C`) is a bottom/mid-loop exit — hoisting
its check to the header would reorder it ahead of earlier body statements. The
producer builds a MID-BODY `If(C)` at the `last`'s position: its TRUE Proj routes to
the loop's exit edge (reusing the loop's own exit Proj/Region — the same single-exit
Region a header-false exit lands on), its FALSE Proj continues the body. Sound only
when the exit value reads a header Phi at the break point (here `$s` is unmodified
before the `last`, so both exit paths carry `%s_phi`); a value mutated before the
`last` and read post-loop is the multi-exit merge case and stays a loud GAP. Loop
runs `$i` = 1 (last? no, `$s`=0+1=1), `$i` = 2 (last? no, `$s`=1+2=3), `$i` = 3 (last
YES → exit before `$s += 3`), so `$s` = 3.

```perl
# source
use 5.42.0;
my $i = 0;
my $s = 0;
while ($i < 5) { $i++; last if $i == 3; $s += $i }
say($s);
```

```behavior
stdout: 3\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%c3    = Constant(3) :Int
%c5    = Constant(5) :Int
%loop  = Loop(%start)
%i_phi = Phi(%c0, region: %loop) :Num
%s_phi = Phi(%c0, region: %loop) :Num
%cmp   = NumLt(%i_phi, %c5) :Boolean
%i_new = Add(%i_phi, %c1) :Num
%brk   = NumEq(%i_new, %c3) :Boolean
%if    = If(%brk)
%s_new = Add(%s_phi, %i_new) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
loop_backedge: %s_phi -> %s_new
branch_control: %loop -> %cmp
control: %start -> %p
L: GREEN
```

## T7 next inside a loop body (t/ blocker: loop control next)

`next` continues to the next iteration — it skips the REST of the body this pass.
`next if C` at position P is exactly `if (!C) { REST-OF-BODY }`: the remaining body
statements run only when the guard is NOT taken, and the back-edge is unchanged. So
the producer lowers it as a mid-body `If(C)` whose FALSE Proj runs the rest of the
body (`$s += $i`) and whose TRUE Proj is empty (skip to the back-edge); `merge()`
Regions the two arms and Phis the accumulator into the back-edge. No loop-control
edge is needed — a `next` is a guard on the remainder, not a control transfer. Over
`$i` = 1,2,3 with `$i == 2` skipped, `$s` = 1 + 3 = 4.

```perl
# source
use 5.42.0;
my $s = 0;
for my $i (1..3) { next if $i == 2; $s += $i }
say($s);
```

```behavior
stdout: 4\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0    = Constant(0) :Int
%c1    = Constant(1) :Int
%c2    = Constant(2) :Int
%c4    = Constant(4) :Int
%loop  = Loop(%start)
%i_phi = Phi(%c1, region: %loop) :Num
%s_phi = Phi(%c0, region: %loop) :Num
%cont  = NumGt(%c4, %i_phi) :Boolean
%skip  = NumEq(%i_phi, %c2) :Boolean
%if    = If(%skip)
%s_add = Add(%s_phi, %i_phi) :Num
%i_new = Add(%i_phi, %c1) :Num
%lp0   = Proj(%loop, index: 0)
%lp1   = Proj(%loop, index: 1)
%lreg  = Region(%lp1)
%nl = Constant("\n") :Str
%co_p  = Coerce(%s_phi : Num -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
loop_backedge: %i_phi -> %i_new
branch_control: %loop -> %cont
control: %start -> %p
L: GREEN
```

## T8 value-context ternary with a branch-guarded element store (t/ blocker)

A ternary in value context whose result is stored into an array element
(`$a[0] = $c ? 9 : 8`). The store is branch-guarded by the ternary select. Currently
a loud GAP; flip to GREEN when value-context-ternary-into-element-store lowers.

```perl
# source
my @a = (1, 2, 3);
my $c = 1;
$a[0] = $c ? 9 : 8;
$a[0]
```

```behavior
return: 9
context: scalar
```

```ir
L: GAP(value-context ternary with a branch-guarded element store not yet lowered)
```

## T9 statement-modifier inside an if/else arm (t/ blocker: untranslatable arm op)

An if/else whose TRUE arm contains a statement modifier (`$x = 5 if $x < 10`). The
modifier compiles to a void-context `and(COND, STORE)` — the arm walk hit that `and`
op and stopped BEFORE the join (an "untranslatable op inside an arm" GAP). The fix
recurses into the same void-context `and`/`or` pad-rebind merge the main walk uses:
the modifier's guarded store becomes `TernaryExpr(COND, stored, prior)` for the
rebound slot, so the arm reaches the join and its value merges into the outer
if/else. With `$c = 1` the true arm runs and `$x < 10` holds, so `$x = 5`.

```perl
# source
use 5.42.0;
my $c = 1;
my $x = 0;
if ($c) { $x = 5 if $x < 10 } else { $x = 1 }
say($x);
```

```behavior
stdout: 5\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c1    = Constant(1) :Int
%x0    = Constant(0) :Int
%c10   = Constant(10) :Int
%lt    = NumLt(%x0, %c10) :Boolean
%c5    = Constant(5) :Int
%mtern = TernaryExpr(%lt, %c5, %x0) :Int
%otern = TernaryExpr(%c1, %mtern, %c1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%otern : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## T10 bare block as a lexical scope (no back-edge)

Perl compiles a bare `{ ... }` block to `enterloop`/`leaveloop` — the SAME opcode
pair a `while` loop uses — but a bare block's `nextop` and `lastop` both point at
the same `leaveloop`, i.e. there is no back-edge. The producer previously routed
every `enterloop` into the while-loop translator regardless of this, which could
silently drop the block's trailing statements or, worse, build a malformed loop
graph (see T12/T13). The fix discriminates on `nextop == lastop`: a back-edge-less
`enterloop` is walked inline as a lexical scope, not a loop, so the block's
contents thread straight onto the enclosing control chain exactly as if the
braces were not there. The block's own value is the last statement's value —
here `print "b\n"`'s own Boolean return, matching perl's `do { ... }` semantics.

```perl
# source
{ my $z = 5; print "b\n"; }
```

```behavior
stdout: b\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%z  = Constant(5) :Int
%sb = Constant("b\n") :Str
%pb = Print(%sb) :Maybe[Boolean]
return %pb
control: %start -> %pb
L: GREEN
```

## T11 block-form package declaration (same enterloop shape as T10)

`package Foo { ... }` compiles to the identical back-edge-less `enterloop` shape
as a bare block (T10) — `feature class`'s block-form `class Foo { ... }` compiles
the same way, which is why 159 of this project's own 166 `lib/` files contain this
opcode shape. Before the fix this could misclassify as a loop; after the fix it is
recognized as a lexical scope and lowers on the same path as T10 rather than
miscompiling. `t/corpus/mdtest/classes.md`'s block-form `class Foo { ... }` cases
are unaffected by this fix (they compile per-package, never reaching the
`__PROGRAM__` path this shape touches) — this case pins the top-level statement
path directly.

```perl
# source
package Foo { print "in\n" }
```

```behavior
stdout: in\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%si = Constant("in\n") :Str
%pi = Print(%si) :Maybe[Boolean]
return %pi
control: %start -> %pi
L: GREEN
```

## T12 bilateral pair: guarded void print inside a bare block, guard FALSE (was silent drop)

The load-bearing bilateral case. A bare block containing a statement-modifier
`if` guarding a void `print`, followed by a second statement in the SAME block —
`{ print "first\n" if $c; print "after\n"; }` — then a THIRD print after the
block closes. Before the fix, `_walk_loop_body` accepted the modifier's `and` op
as the loop HEADER CONDITION (since every `enterloop` was routed to the while-loop
translator), so everything after it — including `print "after\n"` — became
unreachable loop "body" that never ran: a SILENT DROP with no GAP raised. With
`$c = 0` the guard is false, so perl's own output is just `after` then `end` (the
guarded print never fires on this polarity either) — proving this case pins the
"after" print's SURVIVAL through the block boundary, not the guard's polarity.
See T13 for the guard-TRUE bilateral twin (which additionally proves the guarded
print firing). The arm uses a void PRINT, not a scalar rebind, to sidestep an
unrelated pre-existing blocker (`FromOptree.pm:463`, "void-context 'and' arm
combines a void call with a scalar rebind") that fires with no bare block present
at all.

```perl
# source
use 5.42.0;
my $c = 0;
{ print "first\n" if $c; print "after\n"; }
print "end\n";
say(1);
```

```behavior
stdout: after\nend\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0 = Constant(0) :Int
%sf = Constant("first\n") :Str
%pf = Print(%sf) :Boolean
%sa = Constant("after\n") :Str
%pa = Print(%sa) :Boolean
%se = Constant("end\n") :Str
%pe = Print(%se) :Boolean
%c1 = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%c1 : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## T13 bilateral pair: guarded void print inside a bare block, guard TRUE (was signal 11)

The guard-TRUE twin of T12. With `$c = 1`, the SAME bare-block shape's guarded
print now fires: perl's output is `first`, `after`, `end`. Before the fix this
polarity did not silently drop output — it built a malformed loop graph from the
misclassified `enterloop` and `lli` died on **signal 11**. Together T12/T13 are
the genuine bilateral pair the fix requires: one polarity proves the silent-drop
closed, the other proves the segfault closed, over the identical source shape
with only the guard's value flipped.

```perl
# source
use 5.42.0;
my $c = 1;
{ print "first\n" if $c; print "after\n"; }
print "end\n";
say(1);
```

```behavior
stdout: first\nafter\nend\n1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c1a = Constant(1) :Int
%sf  = Constant("first\n") :Str
%pf  = Print(%sf) :Boolean
%sa  = Constant("after\n") :Str
%pa  = Print(%sa) :Boolean
%se  = Constant("end\n") :Str
%pe  = Print(%se) :Boolean
%c1  = Constant(1) :Int
%nl = Constant("\n") :Str
%co_p  = Coerce(%c1 : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D11 postfix if followed by a statement effect

The D4 shape with a `print` AFTER the modifier. The arm is still a pure scalar
rebind -- the print belongs to the NEXT statement, not to the guarded arm -- so
this lowers as a value select exactly like D4 does, and the print runs
unconditionally.

The arm scans (`_arm_has_void_call`, `_arm_has_element_store`) bound their walk
by op ADDRESS, but every caller passed a B::OP OBJECT; a ref numifies to its SV
address, which never equals an op address, so the bound never fired and the
scan ran to the end of the sub. It then found this trailing `print` and reported
it as an in-arm void call, which routed a plain scalar rebind down the
memory-SSA branch path and hit the 2b-3 "void call combined with a scalar
rebind" GAP. The bound is now normalised inside the scans so no caller can pass
the wrong form.

```perl
# source
use 5.42.0;
my $n = 5;
my $x = 0;
$x = 1 if $n > 0;
print $x;
say($x);
```

```behavior
stdout: 11\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%n5   = Constant(5) :Int
%c0   = Constant(0) :Int
%cmp  = NumGt(%n5, %c0) :Boolean
%c1   = Constant(1) :Int
%sel  = TernaryExpr(%cmp, %c1, %c0) :Int
%co   = Coerce(%sel : Int -> Str) :Str
%p    = Print(%co) :Boolean
%nl = Constant("\n") :Str
%co_p  = Coerce(%sel : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## D11b the same shape on the FALSE polarity

D11's partner. Without it D11 passes against a modifier that is taken
unconditionally: with `$n = -5` the guard must NOT fire and `$x` stays 0, while
the trailing print still runs. Both polarities were verified against perl on
stdout and exit status.

```perl
# source
use 5.42.0;
my $n = -5;
my $x = 0;
$x = 1 if $n > 0;
print $x;
say($x);
```

```behavior
stdout: 00\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%n5   = Constant(-5) :Int
%c0   = Constant(0) :Int
%cmp  = NumGt(%n5, %c0) :Boolean
%c1   = Constant(1) :Int
%sel  = TernaryExpr(%cmp, %c1, %c0) :Int
%co   = Coerce(%sel : Int -> Str) :Str
%p    = Print(%co) :Boolean
%nl = Constant("\n") :Str
%co_p  = Coerce(%sel : Int -> Str) :Str
%p  = Print(%co_p, %nl)
return %p
control: %start -> %p
L: GREEN
```

## T14 exit inside a single-branch if (guard TAKEN)

An arm that TERMINATES (`exit`, `die`) needs real control flow for the same
reason a void-call arm does: the effect must be control-dependent on the guard.
The void-branch gate keyed only on an element store or a void call, and an arm
whose ONLY content is a terminator is neither -- so no `If` was built at all,
the terminator was left off the control chain, and the statement AFTER the
branch ran unconditionally.

Measured before the fix: `"1\n2\n"` and exit 0, where perl gives `"1\n"` and
exit 4. Wrong stdout AND wrong status, with no diagnostic. `die` in the same
shape had the identical defect and predates `exit` lowering entirely; an
if/ELSE with a die arm already worked (T2), which is what made it look covered.

```perl
# source
use 5.42.0;
my $c = 1;
say 1;
exit 4 if $c;
say 2;
```

```behavior
stdout: 1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c1  = Constant(1) :Int
%co1 = Coerce(%c1 : Int -> Str) :Str
%nl  = Constant("\n") :Str
%p1  = Print(%co1, %nl)
%if  = If(%p1, %c1)
%pj1 = Proj(%if, index: 1)
%c4  = Constant(4) :Int
%ex  = Call(%c4, dispatch_kind: "builtin", name: "exit")
%pj0 = Proj(%if, index: 0)
%reg = Region(%pj0, %ex)
%c2  = Constant(2) :Int
%co2 = Coerce(%c2 : Int -> Str) :Str
%p2  = Print(%co2, %nl)
return %p2
control: %start -> %p2
L: GREEN
```

## T14b the same shape with the guard NOT taken

T14's partner, and not decoration: with the guard false the program must run to
completion and exit 0, printing BOTH lines. The pre-fix compiler passed THIS
polarity -- it dropped the guard and always fell through -- so a test of the
untaken side alone reads green over the miscompile.

```perl
# source
use 5.42.0;
my $c = 0;
say 1;
exit 4 if $c;
say 2;
```

```behavior
stdout: 1\n2\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c1  = Constant(1) :Int
%co1 = Coerce(%c1 : Int -> Str) :Str
%nl  = Constant("\n") :Str
%p1  = Print(%co1, %nl)
%c2  = Constant(2) :Int
%co2 = Coerce(%c2 : Int -> Str) :Str
%p2  = Print(%co2, %nl)
return %p2
control: %start -> %p2
L: GREEN
```

## T15 die inside a single-branch if (guard TAKEN)

The `die` half of T14. Same defect, same fix: a terminating arm builds real
control flow. Perl exits 255 and never reaches the following statement.

```perl
# source
use 5.42.0;
my $c = 1;
say 1;
die "boom\n" if $c;
say 2;
```

```behavior
stdout: 1\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c1   = Constant(1) :Int
%co1  = Coerce(%c1 : Int -> Str) :Str
%nl   = Constant("\n") :Str
%p1   = Print(%co1, %nl)
%if   = If(%p1, %c1)
%pj1  = Proj(%if, index: 1)
%boom = Constant("boom\n") :Str
%uw   = Unwind(%boom)
%pj0  = Proj(%if, index: 0)
%reg  = Region(%pj0, %uw)
%c2   = Constant(2) :Int
%co2  = Coerce(%c2 : Int -> Str) :Str
%p2   = Print(%co2, %nl)
return %p2
control: %start -> %p2
L: GREEN
```

## T16 nested ONE-ARMED if carrying a void effect (guard TAKEN)

Perl compiles a one-armed `if` and a statement modifier to the SAME `and` op,
so this plain nested block reached the modifier path -- which merges via
`TernaryExpr`, a pure value select with no control flow, and therefore had
nowhere to pin a void effect. It refused.

Depth is NOT the discriminator: a four-deep nest where every level is two-armed
lowers, while this two-deep one-armed nest did not. The discriminator is
one-armed-ness plus a void effect.

Both guards must survive as real branches. The outer merge selects between the
pre-branch value and the INNER merge's result, so the Phi is nested.

```perl
# source
use 5.42.0;
my $x = 1; my $n = 0;
if ($x) { if ($x) { print "in\n"; $n = 7 } }
print "n=$n\n";
```

```behavior
stdout: in\nn=7\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c1   = Constant(1) :Int
%if1  = If(%start, %c1)
%pj1t = Proj(%if1, index: 0)
%if2  = If(%pj1t, %c1)
%pj2t = Proj(%if2, index: 0)
%pj2f = Proj(%if2, index: 1)
%in   = Constant("in\n") :Str
%p1   = Print(%in)
%reg2 = Region(%pj2f, %p1)
%pj1f = Proj(%if1, index: 1)
%reg1 = Region(%pj1f, %reg2)
%c0   = Constant(0) :Int
%c7   = Constant(7) :Int
%phi2 = Phi(%c0, %c7, region: %reg2, predecessors: [%pj2f, %pj2t]) :Int
%phi1 = Phi(%c0, %phi2, region: %reg1, predecessors: [%pj1f, %pj1t]) :Int
return %phi1
branch_control: %pj2t -> %p1
control: %reg1
L: GREEN
```

## T17 nested ONE-ARMED if whose inner guard is FALSE (bilateral pair for T16)

The other polarity. The inner guard is false, so the effect must NOT fire and
the rebind must NOT be observed -- `$n` keeps its pre-branch value through two
levels of merge. A fix that built control flow but paired the merge arms
backwards passes T16 and fails here.

```perl
# source
use 5.42.0;
my $x = 1; my $y = 0; my $n = 0;
if ($x) { if ($y) { print "in\n"; $n = 7 } }
print "n=$n\n";
```

```behavior
stdout: n=0\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c1   = Constant(1) :Int
%if1  = If(%start, %c1)
%c0   = Constant(0) :Int
%if2  = If(%if1, %c0)
%in   = Constant("in\n") :Str
%p1   = Print(%in)
%pre  = Constant("n=") :Str
%co   = Coerce(%c0 : Int -> Str) :Str
%cat  = Concat(%pre, %co)
%p2   = Print(%cat)
return %p2
L: GREEN
```

## T18 elsif whose arm carries a void effect

The spelling that matters most: `elsif` is ordinary code, not a modifier idiom,
and its else-position branch lowers to the same one-armed `and`. Named as a
blocker by `t/cmd/elsif.t` in two other corpus cases.

```perl
# source
use 5.42.0;
my $x = 2; my $n = 0;
if ($x == 1) { $n = 1 }
elsif ($x == 2) { print "two\n"; $n = 7 }
print "n=$n\n";
```

```behavior
stdout: two\nn=7\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%two  = Constant("two\n") :Str
%p1   = Print(%two)
%c7   = Constant(7) :Int
%p2   = Print(%c7)
return %p2
L: GREEN
```

## T19 nested ONE-ARMED if containing a die (guard TAKEN)

The terminating leg of the same refusal. A `die` under a nested branch has to
be seen THROUGH that branch by the arm scan -- otherwise the outer branch takes
the value-merge path and the die escapes its guard, running unconditionally.
Perl exits 255 and never reaches the following statement.

```perl
# source
use 5.42.0;
my $x = 1;
print "before\n";
if ($x) { if ($x) { die "boom\n" } }
print "after\n";
```

```behavior
stdout: before\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%bef  = Constant("before\n") :Str
%p1   = Print(%bef)
%c1   = Constant(1) :Int
%if1  = If(%p1, %c1)
%pj1f = Proj(%if1, index: 1)
%pj1t = Proj(%if1, index: 0)
%if2  = If(%pj1t, %c1)
%pj2f = Proj(%if2, index: 1)
%boom = Constant("boom\n") :Str
%uw   = Unwind(%boom)
%reg2 = Region(%pj2f, %uw)
%reg1 = Region(%pj1f, %reg2)
%aft  = Constant("after\n") :Str
%p2   = Print(%aft)
return %p2
L: GREEN
```

## T20 a rebind-only nested body keeps the VALUE merge (regression guard)

The negative direction, and the reason T16-T19 cannot be satisfied by simply
routing every arm through control flow. A body that only rebinds a pad slot has
no effect to pin, so it must stay on the cheaper value merge -- no `If` is built
at all. A change that made control flow unconditional would pass every case
above and regress this one.

```perl
# source
use 5.42.0;
my $x = 1; my $n = 0;
if ($x) { if ($x) { $n = 7 } }
print "n=$n\n";
```

```behavior
stdout: n=7\n
return: Bool:1
context: scalar
```

```ir
%start = Start()
%c0   = Constant(0) :Int
%c7   = Constant(7) :Int
%c1   = Constant(1) :Int
%t1   = TernaryExpr(%c1, %c7, %c0)
return %t1
L: GREEN
```
