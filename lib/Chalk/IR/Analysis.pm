# ABOUTME: Runs the loader's type-inference passes over a decoded graph set.
# ABOUTME: Consumes graphs + class metadata; produces a typed graph set and the MOP.
use 5.42.0;
use utf8;

package Chalk::IR::Analysis;


use Chalk::IR::Value;
use Chalk::IR::Graph;
use Chalk::IR::NodeFactory;
use Chalk::IR::Node::Coerce;             # _insert_str_coercions builds these
use Chalk::Grammar::Perl::TypeLibrary;   # is_subtype / join_types: the lattice
use Chalk::IR::Node;   # stamp reads gate on isa Chalk::IR::Node
use Chalk::MOP::Sub;   # an anonymous callee's metaobject, from its graph
use Chalk::IR::Transform::UnreadPhis;

# NOTE: no `use Chalk::IR::Loader` here, and none is needed. The passes
# below used to live in that module and were called back into it from here,
# which made the two modules mutually dependent -- a load cycle that only a
# runtime `require` at the call site could break. Moving the bodies here
# dissolves it: the loader decodes, this module analyses, and nothing points
# back. That the cycle existed at all was the code saying the earlier split was
# a file boundary rather than a real one.

# WHY THIS IS A SEPARATE MODULE
#
# These passes were previously called from inside
# Chalk::IR::Loader::load. They are not deserialization: every
# one of them takes GRAPHS (plus class metadata or the MOP) and none touches
# the JSON. An earlier audit described the arrangement as "an
# iterate-to-fixpoint dataflow analysis smeared across a deserializer".
#
# Extracting them makes the phase boundary explicit: load decodes, this
# runs the analysis. The move was verified to be safe before it was attempted:
# no pass mutates the decoded JSON, there is no file-scoped mutable state, and
# nothing reads $data in an order-dependent way. See
# docs/plans/2026-08-24-loader-analysis-pipeline.md, slice 1.
#
# THE PASS ORDER BELOW IS LOAD-BEARING AND IS PRESERVED VERBATIM from the
# original. The comments moved with it. Several orderings encode a fixpoint
# dependency (a caller's type is only knowable once its callee is typed), and
# the sequence was arrived at incrementally against the corpus gate. Do not
# reorder without re-running it.
#
# SCOPE (docs/plans/2026-08-24-loader-analysis-pipeline.md): the loader's job
# is a well-typed Chalk IR and nothing else. These passes currently assign
# REPRESENTATIONS; under the plan they move to the type axis, and the
# vocabulary translation becomes the lowering pass's job. This module is where
# that change will happen.

# run($graphs, $classes) -> \%graphs
#
# $graphs  — hashref of name => Chalk::IR::Graph, freshly deserialized
# $classes — the decoded `classes` section of the wire, or undef
#
# Returns the same graph set (mutated in place, as the passes have always
# done), and nothing else. The MOP is not a second return slot: every graph
# carries it on $g->mop, so a caller reaches it through an edge.
# _ctor_arg_reprs(\%graphs) -> ("class\0param_name" => repr, ...)
# Scan every graph for Call(new) nodes; each binds param_names[i] to inputs[i],
# so it records the repr of the argument passed for each named :param. First
# first construction wins (//=). Two safety constraints the review flagged:
#   (1) DETERMINISM: iterate graphs in a stable (sorted-key) order, so a class
#       constructed more than once with divergent arg reprs resolves the same
#       way every run (the determinism constraint).
#   (2) SAFE REPRS ONLY: infer a field type only for reprs the :param-binding +
#       field-read path actually lowers (Int, Str — proven by field-basic/A5).
#       A Num-looking literal (3.0) whose value is integer would mis-type the
#       field Num and lower into malformed IR (i64 value into a double slot);
#       the constant-DEFAULT path GAPs loudly on Num, so the inference must not
#       be LESS safe. Anything but Int/Str stays uninferred (an honest GAP,
#       exactly as before this inference existed).
my %_INFERABLE_FIELD_REPR = (Int => 1, Str => 1);




# _propagate_computed_reprs(\%graphs) — fixpoint-propagate representations onto
# computed nodes whose inputs are now typed (e.g. a FieldAccess stamped from its
# field type feeds an Add). Mirrors the producer's result-stamp rules so a field
# read flowing into arithmetic carries a repr to the method body root.
my %_COMPUTED_REPR = (
    # A Phi (control-flow value merge) and a TernaryExpr carry the JOIN of their
    # arm reprs -- a merge of two Ints is Int, an Int|Str widens to Str -- the
    # same rule _make_ternary uses. An early-return merged into single-exit
    # (`return X if C`, `E // return X`) reaches the backend as a Region+Phi over
    # the exit values, which the backend cannot lower without an explicit repr.
    # DefinedOr (`$a // $b`) is the same kind of merge: it yields ONE of its two
    # operands, so its repr is their join, exactly as a TernaryExpr's is. It was
    # missing here, so `$a // $b` reached the backend with no representation --
    # invisible while its only consumer was the return epilogue (which reads the
    # repr from elsewhere), and surfacing the moment a Str context needed to
    # coerce it: "Print of a representation-less arg".
    Phi => 'join', TernaryExpr => 'join', DefinedOr => 'join',
    # And (&&) / Or (||) RETURN ONE OF THEIR OPERANDS (`$a && $b` is $a or $b, not
    # a fresh boolean), so the result repr is the JOIN of the operands -- the same
    # rule Phi and TernaryExpr use, because all three are merges of operands.
    #
    # This was 'same' (require the two reprs to agree, yield that repr) because
    # the backend's merge phi is ONE instruction needing ONE machine type, and a
    # mismatched pair could not be lowered at all. It can now: the backend
    # bridges a non-conforming ARM with a coercion to the node's repr, so the
    # join is what tells it WHICH type to bridge to. Measured, 'join' is a strict
    # superset of 'same' here -- it types Boolean&&Boolean -> Boolean and Int&&Int -> Int
    # exactly as before, and additionally types Int&&Str -> Str and
    # Int&&Num -> Num, which 'same' left untyped.
    #
    # Boolean mixed with a chain member (Int&&Boolean, Boolean&&Str) still joins to undef
    # -- Boolean is a sibling of the Int <: Num <: Str chain under Scalar, not a
    # point on it -- and stays a loud GAP, as it did under 'same'.
    And => 'join', Or => 'join',
    Add => 'join', Subtract => 'join', Multiply => 'join', Negate => 'join',
    Divide => 'Num', Power => 'Num', Modulo => 'Int',
    BitAnd => 'Int', BitOr => 'Int', BitXor => 'Int',
    LeftShift => 'Int', RightShift => 'Int', Complement => 'Int',
    Concat => 'Str', Count => 'Int',
    # ref($x) reads the type/class name of a reference -- always a Str,
    # regardless of the operand (ref($obj) -> class name, ref([...]) -> "ARRAY").
    RefType => 'Str',
    # Predicates are always Boolean. Defined/Not gate an early-return guard
    # (`E // return X` lowers to If(Not(Defined(E)))); the backend needs an
    # explicit Boolean repr on the If condition to emit an i1 branch.
    (map { $_ => 'Boolean' } qw(
        NumEq NumLt NumGt NumLe NumGe NumNe StrEq StrLt StrGt StrLe StrGe StrNe
        Defined Not)),
    NumCmp => 'Int', StrCmp => 'Int',
);

# Nodes whose OWN repr is fixed by their kind (RC1). A RegexMatch result is a
# boolean whatever it matched.
#
# ArrayLiteral/HashLiteral ARE NOT HERE, and the reason is the whole point of
# the 2026-08-31 producer rename. The op used to be called `ArrayRef`, and this
# table read `ArrayRef => 'ArrayRef'` -- the op name used AS the type. That is
# only correct when the constructor is named for the thing it produces, and it
# is not: one `ArrayLiteral` builds BOTH `[1,2,3]` (a genuine reference,
# stamp=ArrayRef) and `my @a = (10,20,30)` (a plain array, stamp=Array). Seeding
# from the op name stamped every lexical array as a reference.
#
# The producer already sends the right answer on the wire, so there is nothing
# to seed: the literal's repr is whatever its stamp says. The same conflation
# cost 37 corpus spec blocks and one wrong fix of mine on the consumer side, and
# it died loudly in the producer's own code the moment the two strings differed.
my %_CONST_TYPE_REPR = (
    integer => 'Int', int => 'Int', number => 'Num', float => 'Num',
    string => 'Str', boolean => 'Boolean', bool => 'Boolean', undef => 'Undef',
);
# _computed_repr($node) -> its row of %_COMPUTED_REPR, or ''; + - * / % under
# `use integer` give an Int whatever they take.
sub _computed_repr ($node) {
    my $op = $node->operation;
    return 'Int' if $op =~ /\A(?:Add|Subtract|Multiply|Divide|Modulo)\z/ && _under_integer($node);
    return $_COMPUTED_REPR{$op} // '';
}

my %_SEED_REPR = (
    RegexMatch => 'Boolean',
);

# _insert_str_coercions(\%graphs) — wrap a non-Str operand of a Str-context
# operator in a Coerce(X -> Str).
#
# Print(Str...) and StrEq/StrNe(Str, Str) take Str; a non-Str operand is bridged
# by a coercion rather than the operator learning a representation. The producer
# does this at its build site, but only for an operand that carries a STAMP
# there. A call's return type is not known until the loader resolves the callee
# (`say($c->get)`), so the producer sees an unstamped operand and correctly
# declines to guess — leaving it to arrive here typed.
#
# Runs after every repr fixpoint, the first point the operand's representation
# is known. Idempotent: an operand already produced by a Coerce is skipped, so a
# graph loaded twice does not stack coercions.
# Nodes whose OWN contract fixes an operand repr, independent of any source
# signature. `Print(Str...)` is the standing example: the IR node lowers ONE
# representation and every argument position is Str, while the source builtin
# `print` is variadic over `List` because perl flattens a LIST into it. Those are
# two different claims about two different things -- see the `print @a` case in
# t/corpus/mdtest/statements.md -- so the node contract is stated HERE, on the
# node, and is not sought in TypeLibrary's builtin table.
#
# Everything else asks the signature. This hash exists for genuine node-level
# contracts only; an entry that merely restates a source signature belongs in
# TypeLibrary instead.
my %_NODE_OPERAND_REPR = (Print => 'Str');


# The scalar representations a value can be CONVERTED to, keyed by source repr.
# WHICH COERCIONS EXIST IS A FACT ABOUT PERL, and this table states it. It is
# T1: it models the language, and it must be derivable from perl's behaviour
# alone. Measured on 5.42.0 -- every one of the 16 pairs admitted here is a
# conversion perl performs, and the 4 excluded all share a target, because
# perl has no operation producing undef from a value.
#
# IT MUST NOT BE DEFINED BY WHAT ANY TARGET CAN LOWER. This comment used to
# open "Mirrors the arms _lower_coerce implements (Context.pm)", which made a
# type-system fact answerable by one backend: a target with a missing arm
# would have deleted a legal conversion from the language model, and a second
# target would have had no say at all.
#
# T1 is the CHECKER -- it establishes a well-formed IR and a program as
# type-safe as it can be made, the way TypeScript's checker does. Each T2 is
# a FUNCTOR into a different category: LLVM's machine types today, and a Perl
# target (TypeScript-to-JavaScript) is the obvious second.
#
# AND AN SV IS NOT A TYPE, which is the whole reason this layer exists. An SV
# carries flags for WHICH SLOTS ARE CURRENTLY POPULATED -- IOK, NOK, POK --
# not what the value IS, and they change as the value is used. Measured with
# Devel::Peek on 5.42.0:
#
#     my $x = "5";        SV = PV     FLAGS = (POK, IsCOW, pPOK)
#     my $y = $x + 0;     SV = PVIV   FLAGS = (IOK, POK, IsCOW, pIOK, pPOK)
#
# Same SV, same value, different answer -- reading it numerically populated a
# second slot. So "what type is this SV" has no stable answer at runtime;
# there is a bag of cached interpretations instead. Chalk decides the type
# BEFORE lowering precisely so a target does not have to ask that question,
# and so the answer cannot change underneath it.
#
# A functor into a category that is not total over the source NEED NOT BE
# TOTAL -- we map the arrows we can map. So a coercion this target cannot
# lower is a PARTIALITY to be named, not a defect in T1, and T1 does not get
# edited down to fit it (perigrin, 2026-09-02).
#
# The relationship is still checked -- t/bootstrap/ir/every-legal-coercion-is-
# lowered.t asks the backend, pair by pair, whether each legal coercion has an
# implementation -- but a failure there is a HOLE IN THE TARGET, to be fixed
# in T2, never by editing this table down to fit.
#
# Aggregates (Array/Hash/ArrayRef/HashRef/CodeRef) are deliberately ABSENT: no
# conversion from an aggregate to a scalar repr is defined, so an aggregate in a
# scalar position is a type error to REPORT, not a coercion to invent.
#
# EVERY KEY HERE IS A LATTICE TYPE, and that is a rule rather than an accident.
# This table is T1 -- it reasons about the TYPE axis. `Slot` had a row here
# (Slot => { Str => 1 }) and should never have: `Slot` is not a Chalk type. It
# has no parent, no children and no membership rule; it names the
# { i1 defined, i8 tag, i64 payload } cell that the TYPE `Scalar` encodes as.
# Naming it here was T2 vocabulary leaking into a T1 table, which is the exact
# confusion the functor exists to remove.
#
# The row was also unreachable: measured across every fixture in
# t/bootstrap/ir/data/, `_coercion_exists` is called with `Int` and nothing
# else -- `Slot` never appears as a source, because nothing in lib/ stamps it
# and the wire never carries it (the loader drops a Slot stamp on sight, see
# Loader.pm). So removing it changes no behaviour; it removes a claim
# that a repr can be a coercion SOURCE at the type layer.
#
# Pinned by t/bootstrap/ir/no-repr-names-at-t1.t, which fails if a
# representation name reappears in live T1 code.
my %_COERCIBLE_TO = (
    Int   => { Num => 1, Str => 1, Boolean => 1 },
    Num   => { Int => 1, Str => 1, Boolean => 1 },
    # Str -> Int was MISSING while the backend implemented it
    # (Context.pm:2858). perl reads the string as a number and then truncates
    # toward zero -- `int("3.9abc")` is 3 -- so it is Str->Num composed with
    # Num->Int, both of which were already here. Its absence meant the loader
    # declined to insert the Coerce and the operand GAPped downstream for a
    # conversion that works.
    #
    # IT WENT STALE RATHER THAN BEING WRONG WHEN WRITTEN, which is the point.
    # This table was authored 2026-08-26 (f92c6869) and was accurate then. The
    # backend GAINED the Str->Int arm on 2026-08-31 (91d50c1b), added for the
    # %Slot tag dispatch -- reading a cell as Int has to enumerate the Str tag,
    # because the cell may hold one. Nothing linked the two, so one side moved
    # and the other did not. Two days, and the only symptom was a GAP that
    # blamed the wrong layer.
    #
    # Pinned by t/bootstrap/ir/every-legal-coercion-is-lowered.t.
    Str   => { Num => 1, Int => 1, Boolean => 1 },
    Boolean  => { Int => 1, Num => 1, Str => 1 },
    Undef => { Int => 1, Num => 1, Str => 1, Boolean => 1 },

    # SCALAR HAS A TRUTH VALUE, and this row was missing entirely -- Scalar
    # appeared nowhere as a coercion SOURCE, so `_coercion_exists('Scalar',
    # 'Boolean')` was false and `&&`/`||` over a tagged cell refused for want
    # of a conversion T1 said did not exist.
    #
    # It exists. Measured on 5.42.0 across one witness per branch of Scalar --
    # Int, Num, Str, Undef, Boolean and a reference, including the pairs a
    # naive reading gets wrong ("0" is false, "00" is TRUE, "" is false, a ref
    # is true): every inhabitant produces a boolean, and NONE dies doing it.
    # perl's truthiness is total.
    #
    # THE ARGUMENT IS COMPOSITIONAL, which is why only this one target is
    # added. Scalar is the JOIN of the single-value types; every member
    # individually coerces to Boolean (see the four rows above), so the join
    # does too. It is NOT added for Int/Num/Str: narrowing a tagged cell to a
    # specific reading is a different question -- which reading? -- and the
    # honest answer there is still the tag dispatch, not a coercion row.
    #
    # AND IT IS NOT SUBTYPING. Scalar is the PARENT of Str on the lattice;
    # `Scalar <: Boolean` would invert the hierarchy. A coercion says a
    # conversion is DEFINED, not that one type contains the other -- the
    # distinction this table's own header insists on, and the one that
    # `ArrayRef -> Num` (legal, lossy, not a subtype) exists to illustrate.
    # Pinned by t/bootstrap/ir/scalar-has-a-truth-value.t.
    Scalar => { Boolean => 1 },
);

# hydrate($graphs, $classes) -> \%graphs
#
# THE LOADER'S HALF. Replays the wire's raw `classes` records into a sealed MOP
# and attaches it to every graph. This is the only half that needs the raw
# section, and the three field-inference passes run here, BEFORE the seal, for
# a structural reason: field types must land on the records while they are
# still mutable, because MOP::Field has no type setter. They infer ONTO THE
# RECORDS -- construction, not inference over graphs.
# narrow_return_type($meta, $type) -- WHOLE-PROGRAM ANALYSIS's answer for a
# sub's or a method's return type, onto its metaobject: it may NARROW what is
# there (the wire's, or an earlier pass's), never weaken it (t/bootstrap/
# loader-return-type.t). `Unknown` and undef are not determined types, so any
# answer replaces them. The lattice is the compiler's (TypeLibrary), so the
# rule is analysis's, not the metaobject's: the MOP depends on nothing above
# it (t/bootstrap/mop-depends-on-nothing.t); the loader only loads.
sub narrow_return_type ($meta, $type) {
    die "MOP: return type must be defined\n" unless defined $type;
    my $have = $meta->return_type;
    if ( defined $have && $have ne 'Unknown' ) {
        return $have if $type eq $have;
        unless ( Chalk::Grammar::Perl::TypeLibrary::is_subtype( $type, $have ) ) {
            my $where = $meta->class->name . "::" . $meta->name;
            die "MOP: refusing to widen $where return type from "
              . "'$have' to '$type' -- a return type may only narrow.\n";
        }
    }
    return $meta->set_return_type($type);
}

# ============================================================================
# INTEGER INTERVALS -- range analysis over the program's integer values.
#
# WHAT IT ANSWERS. For each value T1 stamps Int, an interval [lo, hi] that
# holds perl's value of it, or none (nothing proven). A target holding an
# integer in a machine word asks here before it uses a plain word op: perl's
# integers do not wrap -- past IV_MAX an integer + - * is a UV, past UV_MAX an
# NV (pp_add, pp_subtract, pp_multiply) -- so a word op is perl's only where
# the interval proves the result an IV. Anywhere else the target takes the
# general path that makes perl's IV, UV or NV.
#
# WHERE IT LIVES (docs/plans/2026-08-31-t2-is-a-narrowing-analysis.md, "SSA
# does most of the work for intervals"): "this value is in 0..255" is
# target-independent, so it is T1's; each value is defined once, so an
# interval attaches to the DEFINITION and no later mutation invalidates it.
# Loop-carried values need a widening at the Phi -- one known place.
#
# THE DOMAIN. lo and hi are native integers within [IV_MIN, IV_MAX], undef
# for -inf / +inf; a node not modelled has no interval (anything). A bound
# that would leave the IV range is undef: it SATURATES. Nothing asks of a
# value past the IV range -- T2 asks whether one is an IV (int_is_iv) and
# whether it is within 2**53 (int_within), each to take a faster path where
# it may, the general one where not -- so a bound past it would answer
# nothing. Every bound is computed exactly (_iv_add, _iv_sub, _iv_mul check
# against the edge before they compute).
#
# AN NV'S ROUNDING bounds nothing kept. perl does + - * in NVs only where an
# operand or the exact result is past [IV_MIN, UV_MAX] (an integral NV within
# it is taken as the integer): such a value is on a side the interval leaves
# unbounded, and at least 2**63 in size there -- past every bound kept, by
# more than an NV of that size rounds. Each kept bound still holds of it.
#
# THE ALGORITHM. Round-robin to a post-fixpoint, widening a loop Phi's bound
# to infinity the second time it moves; then a few narrowing rounds, each
# taking a node's new interval only where it lies within the old. A loop's
# test bounds its Phi for the nodes evaluated only in its body (the loop is
# entered only where the test held): `$i < $n` gives $i <= hi($n) - 1 there,
# which is what keeps a counter's `$i + 1` an IV. Sound throughout: nothing is
# guessed, a node it cannot model is anything.
# ============================================================================
# WHERE THE ANSWERS ARE KEPT. On the nodes: a value's interval in its
# int_interval, and a Return's intervals_analysed once its program has been
# run. Each lives and dies with its node, so no table beside the graph is
# needed, and nothing outside chalk is loaded (CLAUDE.md constraint 5).
use constant { IV_MAX => 9223372036854775807, IV_MIN => -9223372036854775807 - 1 };

# int_interval($node) -> ($lo, $hi) perl's value of $node lies in (each
# within [IV_MIN, IV_MAX], undef for unbounded), or () where nothing is proven.
sub int_interval ($node) {
    return () unless blessed($node) && $node->can('int_interval');
    my $iv = $node->int_interval // return ();
    return ( $iv->[0], $iv->[1] );
}

# int_within($node, $lo, $hi) -> true where $node's interval is proven
# within [$lo, $hi] (integers, or decimal strings an IV holds).
sub int_within ($node, $lo, $hi) {
    my ( $a, $b ) = int_interval($node) or return 0;
    return 0 unless defined $a && defined $b;
    return $a >= $lo && $b <= $hi ? 1 : 0;
}

# decimal_is_iv($decimal) -> an IV holds the integer the decimal string
# ([-+]?\d+, leading zeros and all) spells: within [IV_MIN, IV_MAX]. Asked of
# its digits -- by count, then as strings of one length -- never of an NV,
# which rounds past 2**53.
sub decimal_is_iv ($d) {
    my ( $sign, $digits ) = $d =~ /\A([-+]?)0*(\d+)\z/ or return false;
    my $edge = $sign eq '-' ? '9223372036854775808' : '9223372036854775807';
    return length $digits < 19 || length $digits == 19 && $digits le $edge;
}

# int_is_iv($node) -> true where $node is proven an IV (within [IV_MIN, IV_MAX]).
sub int_is_iv ($node) { return int_within( $node, IV_MIN, IV_MAX ) }

# not_a_value_type($type) -> why $type is no value's type, or undef for one
# that is. These have no layout at any width on any target -- not "not yet
# narrowed" but "nothing to narrow to": List is signature vocabulary, None
# the empty type, Void arity 0. A target narrowing a stamp asks this first.
my %NOT_A_VALUE = (
    List => "'List' is signature vocabulary -- it answers 'what does this "
          . "parameter position accept?' and denotes a SEQUENCE, so no "
          . "single-value layout exists at any width",
    None => "'None' is the lattice BOTTOM, the empty type, inhabited by "
          . "nothing -- there is no value to lay out",
    Void => "'Void' is arity 0: a position that yields no value, so there "
          . "is nothing to give a layout to",
);
sub not_a_value_type ($type) { return $NOT_A_VALUE{ $type // '' } }

# is_fractional_constant($node) -> true for a Constant whose value is not an
# integer literal (1.5): a value that can be no integer, whatever represents
# it. (B::SoN sends 0.0 as 0, so a fractional literal spelled integral is not
# seen: see t2-narrows-num-from-observations.t.)
sub is_fractional_constant ($node) {
    return false unless blessed($node) && $node->can('operation') && $node->operation eq 'Constant';
    return false unless $node->can('value');
    my $v = $node->value;
    return false unless defined $v;
    return $v !~ /\A-?\d+\z/ ? true : false;
}

# integer_intervals(@returns): the analysis, over every node of the programs
# the Returns end (Chalk::IR::Graph::program_nodes: callees included). A
# Return already analysed is not again.
sub integer_intervals (@returns) {
    my @todo = grep { blessed($_) && $_->can('intervals_analysed') && !$_->intervals_analysed } @returns;
    return unless @todo;
    my ( %seen, @nodes );
    for my $r (@todo) {
        push @nodes, grep { !$seen{ refaddr($_) }++ } Chalk::IR::Graph::program_nodes($r);
    }
    $_->mark_intervals_analysed for grep { $_->operation eq 'Return' } @nodes;
    # (inputs before their users, roughly: program_nodes walks back from the Return)
    my @vals = reverse grep { _iv_modelled($_) } @nodes;
    my %modelled = map { ( refaddr($_) => 1 ) } @vals;
    my $st = { iv => {}, modelled => \%modelled, guard => {}, body => {} };
    my %moved;
    my $done = 0;
    for my $round ( 1 .. 100 ) {
        my $changed = 0;
        for my $n (@vals) {
            my $new = _iv_transfer( $n, $st );
            my $old = $st->{iv}{ refaddr($n) };
            if ( defined $old && defined $new && _iv_loop_phi($n) && ( $moved{ refaddr($n) } // 0 ) >= 2 ) {
                $new = [ ( defined $new->[0] && defined $old->[0] && $new->[0] >= $old->[0] ) ? $old->[0] : undef,
                         ( defined $new->[1] && defined $old->[1] && $new->[1] <= $old->[1] ) ? $old->[1] : undef ];
            }
            next if _iv_eq( $old, $new );
            $st->{iv}{ refaddr($n) } = $new;
            $moved{ refaddr($n) }++;
            $changed = 1;
        }
        unless ($changed) { $done = 1; last }
    }
    # (no post-fixpoint in its rounds: nothing is proven)
    return unless $done;
    for ( 1 .. 4 ) {
        for my $n (@vals) {
            my $new = _iv_transfer( $n, $st );
            my $old = $st->{iv}{ refaddr($n) };
            $st->{iv}{ refaddr($n) } = $new if defined $new && _iv_within( $new, $old );
        }
    }
    for my $n (@vals) {
        my $iv = $st->{iv}{ refaddr($n) } // next;
        $n->set_int_interval($iv);
    }
    return;
}

# _iv_modelled($n) -> the analysis has a rule for $n: an integer constant,
# and + - * unary minus ++ -- % a merge a coercion & length count over
# values T1 stamps Int.
my %IV_OPS = map { ( $_ => 1 ) } qw(Add Subtract Multiply Negate Increment Decrement Modulo Phi Coerce BitAnd Length Count);
# _under_integer($n) -> $n is arithmetic under `use integer`.
sub _under_integer ($n) { return $n->can('integer') && $n->integer ? 1 : 0 }

sub _iv_modelled ($n) {
    return 0 unless blessed($n) && $n->isa('Chalk::IR::Node');
    return 0 if _under_integer($n);    # (it wraps)
    my $op = $n->operation;
    return defined _iv_const($n) ? 1 : 0 if $op eq 'Constant';
    return 0 unless $IV_OPS{$op} && ( $n->stamp // '' ) eq 'Int';    # static type
    return 0 if $op eq 'Phi' && ( $n->memory || $n->inputs->@* < 1 );
    return 1;
}

# _iv_const($n) -> an integer Constant's value, where an IV holds it; else
# undef (one past the IV range bounds nothing: see THE DOMAIN).
sub _iv_const ($n) {
    return undef unless blessed($n) && $n->operation eq 'Constant' && ( $n->const_type // '' ) eq 'integer';
    my $v = $n->value // return undef;
    return decimal_is_iv($v) ? 0 + $v : undef;
}

sub _iv_loop_phi ($n) {
    return $n->operation eq 'Phi' && blessed( $n->region ) && $n->region->operation eq 'Loop';
}

# _iv_of($n, $st) -> $n's interval now: [lo, hi], undef (bottom: none yet)
# for a modelled node not yet reached, [undef, undef] for one not modelled.
sub _iv_of ( $n, $st ) {
    return [ undef, undef ] unless blessed($n) && $st->{modelled}{ refaddr($n) };
    return $st->{iv}{ refaddr($n) };
}

sub _iv_eq ( $x, $y ) {
    return !defined $x && !defined $y unless defined $x && defined $y;
    for my $i ( 0, 1 ) {
        return 0 if defined $x->[$i] != defined $y->[$i];
        return 0 if defined $x->[$i] && $x->[$i] != $y->[$i];
    }
    return 1;
}

# _iv_within($x, $y) -> interval $x lies within $y (undef $y: nothing to lie in).
sub _iv_within ( $x, $y ) {
    return 0 unless defined $x && defined $y;
    return 0 if defined $y->[0] && ( !defined $x->[0] || $x->[0] < $y->[0] );
    return 0 if defined $y->[1] && ( !defined $x->[1] || $x->[1] > $y->[1] );
    return 1;
}

# CHECKED ARITHMETIC on bounds: the exact result where an IV holds it, else
# undef (saturated: see THE DOMAIN); undef in, undef out. Each checks against
# the edge before it computes, so perl's own + - * never leaves the IVs.
sub _iv_add ( $a, $b ) {
    return undef unless defined $a && defined $b;
    return undef if $b > 0 ? $a > IV_MAX - $b : $a < IV_MIN - $b;
    return $a + $b;
}

sub _iv_sub ( $a, $b ) {
    return undef unless defined $a && defined $b;
    return undef if $b > 0 ? $a < IV_MIN + $b : $a > IV_MAX + $b;
    return $a - $b;
}

# (by the operands' sizes: perl's abs of IV_MIN is the UV 2**63, and a
# product of two UVs is exact while a UV holds it, an NV past 2**64 else)
sub _iv_mul ( $a, $b ) {
    return undef unless defined $a && defined $b;
    return 0 if $a == 0 || $b == 0;
    my $size = abs($a) * abs($b);
    return ( $a < 0 ) == ( $b < 0 ) ? ( $size <= IV_MAX ? $size : undef ) : ( $size <= -(IV_MIN) ? 0 - $size : undef );
}

# _iv_corner($x, $xs, $y, $ys) -> a bound product, undef standing for an
# infinity of the sign given: ($v, $sign) pairs. 0 times anything is 0; a
# product past the IV range is an infinity of its sign.
sub _iv_corner ( $x, $xs, $y, $ys ) {
    return [ 0, 0 ] if ( defined $x && $x == 0 ) || ( defined $y && $y == 0 );
    my $sx = defined $x ? ( $x < 0 ? -1 : 1 ) : $xs;
    my $sy = defined $y ? ( $y < 0 ? -1 : 1 ) : $ys;
    return [ _iv_mul( $x, $y ), $sx * $sy ];
}

sub _iv_arith ( $op, $x, $y ) {
    return [ _iv_add( $x->[0], $y->[0] ), _iv_add( $x->[1], $y->[1] ) ] if $op eq 'Add';
    return [ _iv_sub( $x->[0], $y->[1] ), _iv_sub( $x->[1], $y->[0] ) ] if $op eq 'Subtract';
    # Multiply: the four corners, an infinite one by its sign.
    my @c = map { my ( $xv, $xs ) = @$_; map { _iv_corner( $xv, $xs, @$_ ) } [ $y->[0], -1 ], [ $y->[1], 1 ] } [ $x->[0], -1 ], [ $x->[1], 1 ];
    my ( $lo, $hi, $ninf, $pinf );
    for my $c (@c) {
        my ( $v, $s ) = @$c;
        if ( defined $v ) {
            $lo = $v if !defined $lo || $v < $lo;
            $hi = $v if !defined $hi || $v > $hi;
        }
        else { $ninf = 1 if $s < 0; $pinf = 1 if $s > 0 }
    }
    return [ $ninf ? undef : $lo, $pinf ? undef : $hi ];
}

sub _iv_transfer ( $n, $st ) {
    my $op = $n->operation;
    if ( $op eq 'Constant' ) { my $v = _iv_const($n); return [ $v, $v ] }
    if ( $op eq 'Phi' ) {
        my @in = map { _iv_of( $_, $st ) } grep { blessed($_) } $n->inputs->@*;
        @in = grep { defined } @in;
        return undef unless @in;
        my ( $lo, $hi ) = @{ shift @in };
        for my $i (@in) {
            $lo = defined $lo && defined $i->[0] ? ( $i->[0] < $lo ? $i->[0] : $lo ) : undef;
            $hi = defined $hi && defined $i->[1] ? ( $i->[1] > $hi ? $i->[1] : $hi ) : undef;
        }
        # (a loop's accumulator, bounded by the loop's trips: _iv_trip_cap)
        if ( _iv_loop_phi($n) && ( my $cap = _iv_trip_cap( $n, $st ) ) ) {
            $lo = $cap->[0] if !defined $lo || $cap->[0] > $lo;
            $hi = $cap->[1] if !defined $hi || $cap->[1] < $hi;
        }
        return [ $lo, $hi ];
    }
    my @x = map { _iv_operand( $n, $_, $st ) } grep { blessed($_) } $n->inputs->@[ 0 .. ( $op =~ /\A(?:Add|Subtract|Multiply|Modulo|BitAnd)\z/ ? 1 : 0 ) ];
    if ( $op =~ /\A(?:Add|Subtract|Multiply)\z/ ) {
        return undef if grep { !defined } ( $x[0], $x[1] );
        return _iv_arith( $op, $x[0], $x[1] );
    }
    if ( $op eq 'Negate' || $op eq 'Increment' || $op eq 'Decrement' ) {
        my $x = $x[0] // return undef;
        return _iv_arith( 'Subtract', [ 0, 0 ], $x ) if $op eq 'Negate';
        return _iv_arith( 'Add', $x, [ ( $op eq 'Increment' ? 1 : -1 ) x 2 ] );
    }
    if ( $op eq 'Coerce' ) {
        my $in = $n->inputs->[0];
        return [ undef, undef ] unless blessed($in) && ( $in->stamp // '' ) eq 'Int';    # static type
        return $x[0];
    }
    if ( $op eq 'Modulo' ) {
        # (pp_modulo: the result's size below the right side's, its sign the right side's)
        my $r = $x[1] // return undef;
        return [ undef, undef ] unless defined $r->[0] && defined $r->[1];
        return [ 0, $r->[1] - 1 ] if $r->[0] > 0;
        return [ $r->[0] + 1, 0 ] if $r->[1] < 0;
        # (lo <= 0 <= hi: the larger size less one, each side's taken without overflow)
        my $m = -( $r->[0] + 1 ) > $r->[1] - 1 ? -( $r->[0] + 1 ) : $r->[1] - 1;
        return [ -$m, $m ];
    }
    if ( $op eq 'BitAnd' ) {
        # (& with an integer constant not below 0 is on numbers: at most it)
        return [ undef, undef ] if ( $n->can('flavor') ? $n->flavor // '' : '' ) eq 'string';
        my ($c) = grep { defined && $_ >= 0 } map { _iv_const( _iv_uncoerce($_) ) } $n->inputs->@[ 0, 1 ];
        return defined $c ? [ 0, $c ] : [ undef, undef ];
    }
    return [ 0, IV_MAX ] if $op eq 'Length';
    return [ -1, IV_MAX ] if $op eq 'Count';
    return [ undef, undef ];
}

# _iv_step($phi, $st) -> where a loop Phi's back edge is the Phi plus or
# minus one value (an Add, a Subtract, a ++ or a --), that value's interval
# as the body sees it, signed as it moves the Phi; else undef.
sub _iv_step ( $p, $st ) {
    my $v = $p->inputs->[1];
    return undef unless blessed($v) && $st->{modelled}{ refaddr($v) };
    my $op = $v->operation;
    if ( $op eq 'Increment' || $op eq 'Decrement' ) {
        return undef unless blessed( $v->inputs->[0] ) && refaddr( _iv_uncoerce( $v->inputs->[0] ) ) == refaddr($p);
        my $one = $op eq 'Increment' ? 1 : -1;
        return [ $one, $one ];
    }
    return undef unless $op eq 'Add' || $op eq 'Subtract';
    my ( $a, $b ) = $v->inputs->@[ 0, 1 ];
    my $d;
    if    ( blessed($a) && refaddr( _iv_uncoerce($a) ) == refaddr($p) ) { $d = $b }
    elsif ( $op eq 'Add' && blessed($b) && refaddr( _iv_uncoerce($b) ) == refaddr($p) ) { $d = $a }
    else  { return undef }
    my $iv = _iv_operand( $v, $d, $st ) // return undef;
    return undef unless defined $iv->[0] && defined $iv->[1];
    return $iv if $op eq 'Add';
    my $s = _iv_arith( 'Subtract', [ 0, 0 ], $iv );    # (-IV_MIN is past IV_MAX)
    return defined $s->[0] && defined $s->[1] ? $s : undef;
}

# _iv_trip_cap($phi, $st) -> bounds on a loop Phi from the loop's trips, or
# undef. A counter of the loop -- a Phi its test bounds above in the body,
# from a known start, each pass up by at least 1 -- bounds the passes: the
# i-th back edge leaves a counter of at least start + i * step that passed
# the test, so there are at most (bound - start) / step + 1 of them. A Phi
# each pass moves by a value of known interval then stays within its start
# plus that many of them. Kept only where both its bounds are within the IV
# range.
sub _iv_trip_cap ( $p, $st ) {
    my $L = $p->region;
    my $d = _iv_step( $p, $st ) // return undef;
    my $a0 = _iv_of( $p->inputs->[0], $st ) // return undef;
    return undef unless defined $a0->[0] && defined $a0->[1];
    my $trips;
    for my $c ( grep { $_->operation eq 'Phi' && blessed( $_->region ) && refaddr( $_->region ) == refaddr($L) && !$_->memory } ( $L->consumers // [] )->@* ) {
        next unless $st->{modelled}{ refaddr($c) };
        my $g = _iv_guard( $L, $c, $st ) // next;
        next unless defined $g->[1];
        my $k = _iv_step( $c, $st ) // next;
        next unless $k->[0] >= 1;
        my $c0 = _iv_of( $c->inputs->[0], $st ) // next;
        next unless defined $c0->[0];
        my $t = $g->[1] < $c0->[0] ? 0 : _iv_add( _iv_div( _iv_sub( $g->[1], $c0->[0] ) // next, $k->[0] ), 1 ) // next;
        $trips = $t if !defined $trips || $t < $trips;
    }
    return undef unless defined $trips;
    my $cap = [ _iv_add( $a0->[0], _iv_mul( $trips, $d->[0] < 0 ? $d->[0] : 0 ) ), _iv_add( $a0->[1], _iv_mul( $trips, $d->[1] > 0 ? $d->[1] : 0 ) ) ];
    return defined $cap->[0] && defined $cap->[1] ? $cap : undef;
}

# _iv_div($a, $k) -> $a / $k rounded down, for $a >= 0 and $k >= 1: in
# integers, exactly (perl's / goes through an NV past 2**53).
sub _iv_div ( $a, $k ) {
    use integer;
    return $a / $k;
}

sub _iv_uncoerce ($n) {
    $n = $n->inputs->[0] while blessed($n) && $n->operation eq 'Coerce' && blessed( $n->inputs->[0] );
    return $n;
}

# _iv_operand($user, $x, $st) -> $x's interval as $user sees it: a loop's
# Phi, where $user is evaluated only in the loop's body, within its test.
sub _iv_operand ( $user, $x, $st ) {
    my $iv = _iv_of( $x, $st ) // return undef;
    my $p = _iv_uncoerce($x);
    return $iv unless blessed($p) && _iv_loop_phi($p);
    my $L = $p->region;
    my $g = _iv_guard( $L, $p, $st ) // return $iv;
    return $iv unless _iv_in_body( $user, $L, $st );
    my ( $lo, $hi ) = @$iv;
    $lo = $g->[0] if defined $g->[0] && ( !defined $lo || $g->[0] > $lo );
    $hi = $g->[1] if defined $g->[1] && ( !defined $hi || $g->[1] < $hi );
    return [ $lo, $hi ];
}

# _iv_test($Loop) -> the loop's test (wire v2's `loop` profile): the If that
# is the one node following the Loop, whose Proj 1 is a way into the exit
# Region the Loop heads; or undef (a test after effects, or none).
sub _iv_test ($L) {
    my @s = grep { $_->operation !~ /\A(?:Phi|Proj)\z/ } $L->successors;
    return undef unless @s == 1 && $s[0]->operation eq 'If';
    my ($out) = grep { $_->operation eq 'Proj' && $_->index == 1 } $s[0]->successors_by_input;
    return undef unless $out && grep {
        $_->operation eq 'Region' && blessed( $_->head ) && refaddr( $_->head ) == refaddr($L)
    } ( $out->consumers // [] )->@*;
    return $s[0];
}

# _iv_guard($Loop, $phi, $st) -> the bounds the loop's test puts on $phi in
# its body ([lo, hi], either undef), or undef where it puts none: the test
# is the If on the Loop (_iv_test), its condition a numeric comparison
# (perhaps under a not) of $phi with a value of known interval.
my %IV_CMP = ( NumLt => 'lt', NumLe => 'le', NumGt => 'gt', NumGe => 'ge' );
my %IV_FLIP = ( lt => 'gt', le => 'ge', gt => 'lt', ge => 'le' );
my %IV_NOT = ( lt => 'ge', le => 'gt', gt => 'le', ge => 'lt' );
sub _iv_guard ( $L, $p, $st ) {
    my $if = _iv_test($L) // return undef;
    my $t = $if->inputs->[1];
    return undef unless blessed($t);
    my $neg = 0;
    while ( $t->operation eq 'Not' && blessed( $t->inputs->[0] ) ) { $neg = !$neg; $t = $t->inputs->[0] }
    return undef if _under_integer($t);    # (it compares what each truncates to)
    my $c = $IV_CMP{ $t->operation } // return undef;
    $c = $IV_NOT{$c} if $neg;
    my ( $a, $b ) = map { _iv_uncoerce($_) } $t->inputs->@[ 0, 1 ];
    my $other;
    if    ( blessed($a) && refaddr($a) == refaddr($p) ) { $other = $t->inputs->[1] }
    elsif ( blessed($b) && refaddr($b) == refaddr($p) ) { $other = $t->inputs->[0]; $c = $IV_FLIP{$c} }
    else  { return undef }
    # (the other side: a value of known interval, perl's number of it -- an
    # Int, or a Coerce of one)
    my $o = _iv_uncoerce($other);
    return undef unless blessed($o);
    my $known = defined _iv_const($o);
    return undef unless ( $o->stamp // '' ) eq 'Int' || $known;    # static type
    my $ov = _iv_of( $o, $st ) // return undef;
    # phi < o: phi <= hi(o) - 1; phi <= o: hi(o); phi > o: lo(o) + 1; phi >= o: lo(o)
    return [ undef, _iv_sub( $ov->[1], 1 ) ] if $c eq 'lt';
    return [ undef, $ov->[1] ] if $c eq 'le';
    return [ _iv_add( $ov->[0], 1 ), undef ] if $c eq 'gt';
    return [ $ov->[0], undef ];
}

# _iv_in_body($n, $Loop, $st) -> $n is evaluated only in the loop's body: each
# node taking its value is a loop Phi's back edge, a node pinned in the body,
# or itself one evaluated only in the body (a cycle through the body is).
sub _iv_in_body ( $n, $L, $st ) {
    my $memo = $st->{body}{ refaddr($L) } //= {};
    my $k = refaddr($n);
    return $memo->{$k} if exists $memo->{$k};
    $memo->{$k} = 1;    # (coinductive: a cycle stays in the body)
    my $ok = 1;
    my %seen;
    for my $c ( grep { blessed($_) && !$seen{ refaddr($_) }++ } ( $n->consumers // [] )->@* ) {
        my @pos = grep { blessed( $c->inputs->[$_] ) && refaddr( $c->inputs->[$_] ) == $k } 0 .. $c->inputs->$#*;
        next unless @pos;
        if ( $c->operation eq 'Phi' && blessed( $c->region ) && refaddr( $c->region ) == refaddr($L) ) {
            $ok = 0 if grep { $_ != 1 } @pos;
        }
        elsif ( $c->can('control_in') && blessed( $c->control_in ) ) {
            $ok = 0 unless _iv_ctl_in_body( $c->control_in, $L );
        }
        elsif ( $c->operation =~ /\A(?:Loop|Region|If|Proj|Return)\z/ ) { $ok = 0 }
        else { $ok = 0 unless _iv_in_body( $c, $L, $st ) }
        last unless $ok;
    }
    return $memo->{$k} = $ok;
}

# _iv_ctl_in_body($ctl, $Loop) -> control $ctl is within the loop's body:
# back up its chain to the body Proj of the loop's test, not to the Loop.
sub _iv_ctl_in_body ( $x, $L ) {
    my $test = _iv_test($L);
    for ( 1 .. 100_000 ) {
        return 0 unless blessed($x);
        my $op = $x->operation;
        return 1 if $op eq 'Proj' && $test && blessed( $x->inputs->[0] ) && refaddr( $x->inputs->[0] ) == refaddr($test) && $x->index == 0;
        return 0 if refaddr($x) == refaddr($L) || $op eq 'Start';
        $x = $op =~ /\A(?:Region|Proj|Loop)\z/ ? $x->inputs->[0] : $x->can('control_in') ? $x->control_in : undef;
    }
    return 0;
}

sub hydrate ($class, $graphs, $classes = undef) {
    my %graphs = %$graphs;

    # A MOP always exists: a program with no classes still has `main`. The
    # replay below used to be skipped entirely when the wire sent
    # `classes: undef`, which made the MOP an edge that existed for some
    # programs and not others. Normalised once, here, so every pass below sees
    # a hash.
    $classes = {} unless ref $classes eq q{HASH};

    # NO EARLY RESOLVE. This used to run here, BEFORE _attach_call_targets
    # below, so every direct Call reached it with `target` still undef and fell
    # back to the graph-name hash -- measured, exactly once per call, 18 times
    # over the corpus. That fallback was the whole reason the name read
    # survived: the comment in _resolve_direct_calls said it retires "when
    # _attach_call_targets can precede the first resolve", and this call was
    # what stopped it.
    #
    # Measured: deleting it moves nothing (205/205/207/218 before and after).
    # The fixpoint's resolve below does the same work WITH targets attached, so
    # the early pass only ever produced answers the later one recomputes.

    # 4c: a `classes` section (from B::SoN) is replayed into a sealed MOP. Field
    # types must be inferred onto the raw records BEFORE the MOP is sealed, so
    # each declared field carries its type (the backend reads it from the MOP).
    # With an empty $classes the field-inference passes write nothing (their
    # write loops are classes-keyed) and _replay_classes builds the MOP
    # holding just the ADJUST-seeded `main`.

    # AN AGGREGATE FIELD (`field %h`, `field @a`) is the object's reference to
    # a hash or an array of its own; B::SoN declares no type for it (pvm 242).
    for my $c (values %$classes) {
        for my $f (( ref $c eq 'HASH' ? $c->{fields} // [] : [] )->@*) {
            my ($sigil) = ( $f->{name} // '' ) =~ /\A([%@])/ or next;
            # (a default's type, Hash or Array, is what the reference is to)
            $f->{type} = $sigil eq '%' ? 'HashRef' : 'ArrayRef'
                if !defined $f->{type} || $f->{type} =~ /\A(?:Array|Hash)\z/;
        }
    }
    # A :param field's type comes from the constructor argument.
    _infer_param_field_types($classes, \%graphs);
    # Stamp the field reads that are already typed, then propagate so an
    # ADJUST expression over them (`$val * 2`) carries a repr.
    _stamp_field_access_reprs($classes, \%graphs);
    _stamp_list_assign_targets(\%graphs);
    _seed_and_propagate_reprs(\%graphs);
    # RETIRE THE VACUOUS WIDENINGS FIRST, because the inference below reads a
    # STORED VALUE'S repr and that reading is final -- it is written onto the
    # raw field record, and _replay_classes seals the MOP over it a few lines
    # down. There is no later pass that can move a field's type.
    #
    # Measured on classes.md `adjust`: the ADJUST body is
    # `Multiply(Coerce[Scalar -> Num](FieldAccess(0) :Int), Constant(2) :Int)`.
    # The stamp above already narrowed the field read to Int, which leaves the
    # producer's Coerce converting an Int to a supertype nothing asked for --
    # exactly the vacuous widening _narrow_unknown_coercions was taught to
    # retire. Without the retirement here, Multiply joins to Num, $double is
    # sealed `type: Num`, and `Call(double)` inherits Num where the spec pins
    # Int. The retirement only ever moves a stamp DOWN, so running it earlier
    # cannot widen anything a later pass would have to undo.
    _narrow_unknown_coercions(\%graphs);
    # An ADJUST-only field (no :param, no default) is typed from the value an
    # ADJUST stores into it (Assign(FieldAccess-lvalue, value)). Re-stamp the
    # now-typed field reads (the accessor body's FieldAccess) after.
    if (_infer_field_types_from_stores($classes, \%graphs)) {
        _stamp_field_access_reprs($classes, \%graphs);
    }

    my $mop = _replay_classes($classes, \%graphs);

    # The MOP rides on the IR (spec §6). Every graph in this run points at the
    # SAME sealed MOP, so a transform holding one graph reaches the whole
    # program through an edge instead of a graph-set passed alongside it.
    # Attached here, the first point the MOP is sealed.
    $_->set_mop($mop) for values %graphs;
    # The reverse direction of the same edge (T1 spec §6): a graph reaches the
    # MOP, and the MOP reaches every graph in the unit. Attached HERE, in the
    # loader, so it survives the T1 split -- T1 receives one graph and can
    # still reach its siblings without being handed a set.
    $mop->register_graphs(\%graphs);
    # THE HYDRATION HALF ENDS HERE. Everything above replays the wire's raw
    # `classes` records into a sealed MOP and attaches it to every graph --
    # deserialization, reproducing what the frontend sent. Everything below
    # infers types, and reads the MOP through its protocol rather than the
    # records it was built from (a25cae08), which is what lets the two
    # separate at all.
    return \%graphs;
}

# infer($graphs) -> \%graphs
#
# T1'S HALF. Needs only graphs and the MOP edge they carry -- no raw `classes`
# section, which is why it can run after the seal and, in due course, from a
# single graph's MOP registry rather than a set.
#
# ORDERED, NOT INTERLEAVED (perigrin, 2026-08-31): hydration completes, then
# inference runs and reads the result repeatedly. Reading class structure many
# times is inference doing its job against a finished model, not the two being
# entangled.
sub infer ($class, $graphs) {
    my %graphs = $graphs->%*;
    my ($mop) = grep { defined } map { $_->mop } values %graphs;
    return $graphs unless defined $mop;

    # Attach each resolved direct Call's callee METAOBJECT as soon as the
    # MOP exists. This used to run at the very end of load, on the
    # belief that the repr fixpoint below needed to precede it -- measured
    # wrong: _replay_classes seals the MOP ~30 lines BEFORE the direct-call
    # fixpoint, so the metaobject is available to it.
    # (a value Phi nothing reads is removed before any pass types it)
    Chalk::IR::Transform::UnreadPhis->new->run($_) for grep { blessed($_) } values %graphs;
    _answer_sub_defined(\%graphs);
    _rewrite_tied_scalars(\%graphs);
    _attach_call_targets(\%graphs, $mop);
    _class_of_self_chains(\%graphs, $mop);
    _attach_glob_bound_subs(\%graphs, $mop);
    _attach_autoload(\%graphs, $mop);
    _attach_formats(\%graphs, $mop);
    _type_calls_through_named_refs(\%graphs, $mop);
    _type_calls_returning_self(\%graphs);
    _type_run_time_method_calls(\%graphs, $mop);
    _widen_shared_scalar_reads(\%graphs);

    # Universal repr-inference: seed aggregate/regex reprs and fixpoint-propagate
    # through computed + aggregate-read nodes for EVERY graph (class or not).
    # The backend requires a repr on these nodes to lower them (RC1).
    _seed_and_propagate_reprs(\%graphs);

    # Stamp method Calls from the callee's return_repr, then re-propagate: a Call
    # newly types nodes a computed expression consumes (Add over a method-Call
    # result), which the next propagation resolves. This is a FIXPOINT: a method
    # whose BODY consumes a call (`method use_it { $self->a() + 1 }`) has no
    # return_repr until its internal call is stamped AND its body root re-derived,
    # so a caller of use_it can only be stamped on a LATER pass. Loop stamp +
    # propagate until a pass stamps nothing new (zhi 019f5e57). Bounded by the
    # finite number of Call nodes; a graph with no method Calls converges in one
    # pass (stamped==0 immediately).
    while (_stamp_method_call_reprs(\%graphs, $mop) > 0) {
        _seed_and_propagate_reprs(\%graphs);
    }
    # A PACKAGE SUB CALLED AS A METHOD is typed by its body's return, as a
    # direct call is: once here, where its target is attached, before the
    # argument fixpoint (which may not run at all).
    _resolve_direct_calls(\%graphs, 'package methods only');
    _seed_and_propagate_reprs(\%graphs);

    # Direct-call argument binding (F5): a callee's `shift @_` arg-read is typed
    # from the caller's argument repr, then the callee body (and the Call result)
    # re-derive. Fixpoint: a callee reached through a chain is typed once the
    # outer call's arg is known on a prior pass. After seeding, the Call's own
    # result repr is picked up from the callee Return via _resolve_direct_calls'
    # stamp logic, which we re-run to catch calls newly resolvable this pass.
    while (_seed_direct_call_arg_reprs(\%graphs) > 0) {
        _seed_and_propagate_reprs(\%graphs);

        # RETIRE VACUOUS WIDENINGS BEFORE THE CALL IS STAMPED FROM THE CALLEE.
        # The seeding above narrows the callee's argument read (Scalar -> Int),
        # which can leave the producer's Coerce[Scalar -> Num] a no-op over a
        # value already narrower than its target. _resolve_direct_calls stamps
        # the Call from the callee's RETURN, so if that retirement waits until
        # the pass at the end of run(), the callee body settles to Int AFTER
        # every callsite has already taken Num -- measured exactly that way:
        # `Multiply :Int` in main::f with `Call :Num` in the driver, one link
        # apart and both derived from the same edge.
        #
        # The pass is idempotent (it only rebuilds a Coerce whose operand is
        # narrower than its own from_repr, and only retires one whose operand
        # already satisfies the consumer), so running it here does not conflict
        # with the call at the end of run() that narrows what
        # _insert_str_coercions adds later.
        _narrow_unknown_coercions(\%graphs);

        _resolve_direct_calls(\%graphs);

        # A NARROWED BODY MUST CARRY ITS SIGNATURE WITH IT. The method-Call
        # fixpoint above ran BEFORE this one, so a method whose body narrows
        # here (its arg read seeded, its vacuous Coerce retired) was already
        # stamped from the wider reading -- and Target::LLVM emits the callee's
        # signature from the metaobject's return_type while emitting the BODY
        # from the graph. Measured when this was missing: `Counter__inc`
        # emitted `define internal double` over a body whose Add had become
        # i64, and lli refused with "'%tmp_44' defined with type 'i64' but
        # expected 'double'". The two halves of one function disagreed.
        #
        # _stamp_method_call_reprs already reconciles wire against graph and
        # calls narrow_return_type with the narrower, which itself only
        # ever narrows and dies on a widening. So re-running it here cannot
        # weaken a type -- it only lets the metaobject catch up to a body this
        # loop just refined.
        _stamp_method_call_reprs(\%graphs, $mop);
    }

    # A PER-CONTEXT COPY'S RETURNED CALL (Chalk::IR::Loader CONTEXT_COPY) is
    # left untyped by the loader so it is typed here from its callee's face
    # for its context -- the copies only, so no other graph's typing moves.
    my %copies = map { $_ => $graphs{$_} } grep { /\@(?:list|scalar)\z/ } keys %graphs;
    if (%copies) {
        _resolve_direct_calls(\%copies, 0, 'per context');
        _seed_and_propagate_reprs(\%graphs);
    }
    # The loop stamps a Call's result repr in _resolve_direct_calls AFTER the
    # pass's _seed_and_propagate_reprs already ran, so a consumer of the call
    # result (an `$x = foo(5)` Assign) is still untyped when the loop exits. Run
    # one final propagation so the now-stamped Calls flow into their consumers.
    _seed_and_propagate_reprs(\%graphs);

    # 1d: attach the callee METAOBJECT to each resolved direct Call.
    #
    # Call.pm documents `target` as "a MOP::Method/Sub handle ... so codegen can
    # read the callee's graph/params/return-type directly without going through
    # the symbol table at emit time". That is the MOP-shaped contract, and the
    # B::SoN path did not meet it: it set a bare
    # Chalk::IR::Graph, whose own comment explains why -- "a top-level sub is not
    # a MOP class method, so it rides here."
    #
    # Under everything-is-a-class that premise is gone: a file-level sub is a sub
    # of class `main`, and 1a/1b give it a real MOP::Sub. So the callee handle is
    # now available and the flat-graph fallback is no longer the only option.
    #
    # Runs HERE, after _replay_classes has sealed the MOP -- the earlier
    # _resolve_direct_calls passes are part of the repr fixpoint and run before
    # any metaobject exists.

    # Str-context coercions the PRODUCER could not insert. Print(Str...) and
    # StrEq/StrNe(Str, Str) take Str, and the producer wraps a non-Str operand
    # in a Coerce(X -> Str) at its build site -- but only when the operand
    # carries a STAMP there. A method or direct call has no return type until
    # the loader resolves the callee (`say($c->get)`), so the producer sees an
    # unstamped operand, correctly declines to guess, and the operand arrives
    # here typed Int with no coercion in front of it.
    #
    # Runs last, after every repr fixpoint above, because that is the first
    # point the operand's representation is actually known.
    _insert_str_coercions(\%graphs);

    # NARROW the Unknowns. The producer writes from_repr 'Unknown' for a Coerce
    # whose operand it could not type -- honestly, since a direct call's result
    # is not typable until the callee's graph exists. By here every repr
    # fixpoint has run and the operand usually IS typed, so the Coerce can be
    # rebuilt against the narrowed type. Runs last, after _insert_str_coercions,
    # so a coercion inserted there is narrowed too.
    _narrow_unknown_coercions(\%graphs);

    # RECONCILE THE SIGNATURES WITH THE BODIES ONE LAST TIME. The pass above
    # can narrow a METHOD's body -- retiring a vacuous widening inside
    # `method inc { $n += 1 }` moves its Return value from Num to Int -- and it
    # runs after the method-Call fixpoint near the top of run(). Target::LLVM
    # emits a method's SIGNATURE from the metaobject's return_type and its BODY
    # from the graph, so a body narrowed here without a matching signature
    # emits two halves of one function that disagree.
    #
    # Measured when this was missing: `define internal double @Counter__inc`
    # over a body whose Add had become i64, and lli refused the module with
    # "'%tmp_44' defined with type 'i64' but expected 'double'". That is a
    # REFUSAL, not a miscompile -- but the same disagreement one step earlier
    # is how 11.0's bits get read as an i64, which is precisely what
    # ir/call-at-the-abi-unbox-at-the-node.t was written to catch.
    #
    # narrow_return_type only ever narrows and dies on a widening, so this cannot
    # weaken a type another pass established; it lets the metaobject catch up.
    _stamp_method_call_reprs(\%graphs, $mop);

    # AND ONE MORE NARROWING, because the reconciliation above can move a
    # method Call down (Num -> Int) and everything derived from it with it.
    # A Coerce minted by _insert_str_coercions was stamped from the operand as
    # it stood BEFORE that move, so `Coerce[Num -> Str]` can end up reading an
    # Int. It lowers correctly either way -- _lower_coerce reads the operand's
    # live representation and treats from_repr as a fallback -- but the node
    # misdescribes itself, and the corpus shape leg reads the node.
    #
    # Both passes only ever narrow, so this pair converges rather than
    # oscillating: the second call can only act on what the re-stamp moved,
    # and the re-stamp can only move a stamp DOWN a finite lattice.
    # A METHOD CALLED ONLY IN SCALAR CONTEXT returns its value for one: a
    # method is one function, so its value has one type, and when every
    # call of it is scalar a returned list assignment to a field is the
    # right side's count (pvm 141: `method reset_h { %h = () }`).
    # %SCALAR_ONLY_METHOD holds those methods by "Class::name".
    our %SCALAR_ONLY_METHOD = ();
    # ...and those called only in list context, whose returned list
    # assignment to a field Array is that array (its contents after).
    our %LIST_ONLY_METHOD = ();
    # A METHOD RETURNING `values %field` OR `keys %field` returns that list, as
    # an array, whatever its calls' contexts: a call in list context reads the
    # array, one in scalar context its count -- as perl's values/keys give.
    our %LIST_VALUED_METHOD = ();
    my %wants;
    for my $g (values %graphs) {
        for my $c (grep { $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'method'
                          && defined $_->class_name } _all_graph_nodes($g)) {
            $wants{ $c->class_name . '::' . ( $c->name // '' ) }{ $c->want // 'unknown' } = 1;
        }
    }
    # Every method graph, called or not: its body is lowered either way.
    for my $m (sort keys %graphs) {
        my ($r) = grep { blessed($_) && $_->operation eq 'Return' } $graphs{$m}->returns->@*;
        my $v = $r ? $r->inputs->[0] : undef;
        next unless blessed($v) && $v->operation eq 'Call' && ( $v->dispatch_kind // '' ) eq 'builtin'
            && ( $v->name // '' ) =~ /\A(?:values|keys)\z/
            # Its CALLER'S context, not its own: `scalar(keys %h)` is always a count.
            && ( $v->want // '' ) ne 'scalar'
            # A HASH FIELD by its declaration -- one nothing stores to arrives
            # stamped Unknown.
            && grep {
                my $fa = $_;
                blessed($fa) && $fa->operation eq 'FieldAccess' && grep {
                    $_->fieldix == $fa->field_index && $_->sigil eq '%'
                } ( eval { $mop->for_class($fa->field_stash)->fields } )
            } $v->inputs->@*;
        next if grep { !/\A(?:scalar|list|void)\z/ } keys +($wants{$m} // {})->%*;
        $LIST_VALUED_METHOD{$m} = 1;
        for my $g (values %graphs) {
            $_->set_stamp( ( $_->want // '' ) eq 'list' ? 'Array' : 'Int' ) for grep {
                $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'method'
                    && ( $_->class_name // '' ) . '::' . ( $_->name // '' ) eq $m
            } _all_graph_nodes($g);
        }
    }
    for my $m (grep { join(',', keys $wants{$_}->%*) =~ /\A(?:scalar|list)\z/ && $graphs{$_} } keys %wants) {
        my $ctx = join(',', keys $wants{$m}->%*);
        my ($r) = grep { blessed($_) && $_->operation eq 'Return' } $graphs{$m}->returns->@*;
        my $v = $r ? $r->inputs->[0] : undef;
        my ($t) = blessed($v) && $v->operation eq 'Assign' ? grep { blessed($_) && $_->operation eq 'FieldAccess' } $v->inputs->[0] : ();
        my $agg = $t ? ( $t->stamp // '' ) =~ s/Ref\z//r : '';
        next unless $agg eq 'Hash' && $ctx eq 'scalar' || $agg eq 'Array';
        ( $ctx eq 'scalar' ? \%SCALAR_ONLY_METHOD : \%LIST_ONLY_METHOD )->{$m} = 1;
        # Its calls -- every one in that context -- read the count, or the array.
        for my $g (values %graphs) {
            $_->set_stamp($ctx eq 'scalar' ? 'Int' : 'Array') for grep {
                $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'method'
                    && ( $_->class_name // '' ) . '::' . ( $_->name // '' ) eq $m
            } _all_graph_nodes($g);
        }

    }

    # A SCALAR-CONTEXT CALL THE PRODUCER TYPED A LIST, of a sub whose Return
    # has a scalar face, is that face's type -- the reading lowering takes
    # (return_reading_for_want). A bare `return` is undef there, not the
    # empty list (pvm 144).
    for my $g (values %graphs) {
        for my $c (grep {
            $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'direct'
                && ( $_->want // '' ) eq 'scalar' && ( $_->stamp // '' ) eq 'List'
                && blessed($_->target) && $_->target->can('graph') && $_->target->graph
        } _all_graph_nodes($g)) {
            my ($ret) = grep { blessed($_) && $_->operation eq 'Return' } $c->target->graph->returns->@*;
            my $face = $ret && $ret->can('scalar_value') ? $ret->scalar_value : undef;
            $c->set_stamp($face->stamp) if blessed($face) && !_stamp_is_absent($face) && $face->stamp ne 'List';
        }
    }

    # A `//` THE PRODUCER TYPED A LIST over a scalar-context call: once the
    # call takes its scalar face (_resolve_direct_calls), neither side is a
    # list, and its value is their join (pvm 144: `scalar(g()) // "u"`).
    for my $g (values %graphs) {
        for my $n (grep { $_->operation eq 'DefinedOr' && ( $_->stamp // '' ) eq 'List' }
                   _all_graph_nodes($g)) {
            my @in = grep { blessed($_) } $n->inputs->@[0, 1];
            next unless @in == 2 && !grep { _stamp_is_absent($_) || $_->stamp =~ /\A(?:List|Array|Hash|Unknown)\z/ } @in;
            $n->set_stamp(Chalk::Grammar::Perl::TypeLibrary::join_types($in[0]->stamp, $in[1]->stamp));
        }
    }

    _narrow_unknown_coercions(\%graphs);
    _type_calls_by_context(\%graphs);
    # ...and what merges such a call (a per-context copy's return Phi) follows it.
    _seed_and_propagate_reprs(\%graphs);

    # THE EXIT INVARIANT -- NOT YET ENFORCED. See
    # _assert_value_nodes_are_typed below for why it is off and what has to
    # happen before it can be turned on.
    #
    _assert_value_nodes_are_typed(\%graphs);

    # INTEGER INTERVALS, last: over the graphs as typed, once every stamp has
    # settled (the analysis models what T1 stamps Int).
    integer_intervals( map { $_->returns->@* } grep { $_ } values %graphs );

    # The graph set IS the result. $mop is not returned alongside it -- it was
    # attached to every graph above, so a caller wanting the MOP asks a graph
    # for it rather than destructuring a second slot.
    return \%graphs;
}

# run($graphs, $classes) -> \%graphs
#
# THE COMPOSITION, kept so the ~49 existing callers do not move in this commit:
# hydrate-then-infer and nothing else. A caller wanting only a faithful
# reproduction of the wire calls hydrate; T1 calls infer.
sub run ($class, $graphs, $classes = undef) {
    $class->hydrate($graphs, $classes);
    return $class->infer($graphs);
}


# _assert_value_nodes_are_typed($graphs)
#
# THE INVARIANT: a Chalk::IR::Value node has a stamp after analysis. A control
# node does not, and must not -- it defines no value, so there is no type for
# it to carry and asking is a category error.
#
# WHY THIS IS CHECKED HERE rather than in Chalk::IR::Value's ADJUST (which is
# how the PRODUCER enforces the same rule, perl5-son SoN::IR::Value): chalk's
# loader constructs every node first (Loader.pm:158) and assigns types
# afterwards (:181 and the passes above). An ADJUST would fire on every node
# before any pass had a chance to type it. The producer can use ADJUST because
# it builds a node only once it knows the value; chalk cannot.
#
# WHY IT MATTERS. Once this holds, `defined $node->stamp` STOPS
# DISCRIMINATING for value nodes -- it is always true. The nine guards in the
# loader that use it as "already decided" are then asking a question with a
# fixed answer, and must be re-expressed as `_is_narrowed` (committed to
# something, versus still Unknown).
#
# ============================================================================
# CURRENTLY DISABLED. THE INVARIANT DOES NOT HOLD YET -- and turning this on is
# how we found that out, which is the point of writing it before relying on it.
#
# Enabling it drops the corpus gate 218 -> 200, with 18 cases failing.
#
# THE KIND BREAKDOWN THAT WAS RECORDED HERE WAS WRONG, and the way it was wrong
# is worth keeping. It read:
#
#     Phi 21, ArgsSource 18, LexicalAccess 12, Call 6, Ref 3
#
# Those counts came from loading whole producer JSON files, which carry the
# producer's OWN internals (B::GV::SAFENAME, B::SoN::_cv_is_user_code,
# Exporter::Heavy, ...) alongside the program under test. They described perl's
# guts, not Chalk's corpus. A follow-up census scoped the way the corpus gate
# scopes -- ProgramRunner's not_package= exclusion list -- found:
#
#     LexicalAccess   3 of 3   (ALL of them; closed, see _stamp_field_access_reprs)
#     ArgsSource  1 of 1   (the `shift @_` read in a sub with args)
#
# Two kinds, not five. `Phi`, `Call` and `Ref` do not appear in user code at
# all at this sample size. And the cascade that breakdown implied does not
# exist: the DOWNSTREAM count (untyped node with an untyped input) is ZERO --
# every untyped node is its own root, so there is no single hole to find whose
# closure fixes the rest.
#
# An even earlier 7-program census suggested the invariant already held. It did
# not. Between them the lesson is the same twice: a sample that is not scoped
# the way the gate is scoped will mislead in whichever direction it happens to
# be unrepresentative.
#
# MEASURED AGAINST THE FULL 218-CASE CORPUS (2026-08-25), which is what the
# eight-program caveat above asked for. Sixteen untyped Value nodes in total:
#
#     Phi          7   DOWNSTREAM   main::__PROGRAM__
#     ArgsSource   6   root         main::f, main::id
#     Call         2   root         main::__PROGRAM__
#     Ref          1   root         main::__PROGRAM__
#
# So the real work was NINE root nodes in three kinds. The seven Phis are all
# downstream -- untyped because their inputs are -- and should resolve when the
# roots do rather than needing rules of their own.
#
# ARGSSOURCE IS CLOSED (perl5-son 714ec0e), taking 6 of the 9 roots with it.
# Re-measured after: SIXTEEN -> TEN untyped, THREE roots left (Call 2, Ref 1),
# and ArgsSource does not appear at all.
#
# The fix was to stamp `@_` as `Array` at the producer. It defaulted to
# `Unknown`, which claims inference FAILED when nothing had ever asked: `@_` is
# an array of scalars structurally, for every sub, with no inference required.
# (`List` would be one level too wide -- that is the flattening notion, and the
# backend refuses it as signature vocabulary.)
#
# An earlier note here argued AGAINST stamping it, on two grounds. Both were
# wrong, and the record is kept because the reasoning is the reusable part:
#
#   - "Array[Scalar] does not lower, so the stamp is useless." True about the
#     ELEMENT, irrelevant to the CONTAINER. %Array* has had a machine encoding
#     all along, and nothing reads ArgsSource as a value -- `shift` and `$_[0]`
#     mint their own nodes, typed from the callsite. Only `my @a = @_` needs
#     the element type, and that shape stays a GAP.
#   - "It would paper over the real defect: a parameter read should not route
#     through @_ as a MEMORY READ (Parameter.pm)." That defect is real and
#     already fixed for the case it covers -- a signature sub mints Parameter
#     nodes and has no ArgsSource at all. `shift` is not that case: it MUTATES
#     the list, which is a genuine array operation, so ArgsSource is the right
#     node there and typing it is not papering over anything.
#
# THIS IS A REAL GAP IN THE LOADER'S TYPING, not a bad assertion. Each of the
# five is a node that DEFINES a value and reaches lowering with no type, which
# is exactly the GIGO condition the analysis pipeline exists to remove
# (docs/plans/2026-08-24-loader-analysis-pipeline.md). `LexicalAccess` in a
# `:reader` accessor body is the clearest instance: `Pair::left` returns a pad
# read that nothing types.
#
# TO ENABLE: close the three remaining roots, or narrow the assertion to the
# kinds that are genuinely covered and widen it as each is fixed. LexicalAccess and
# ArgsSource are closed. Call (2) and Ref (1) are unexamined, and the 7 Phis
# should follow from them without rules of their own -- worth re-measuring
# rather than assuming, since every census this session has corrected the one
# before it.
#
# Do NOT enable it by weakening it to "warn" -- a contract nothing enforces is
# the state this function was written to end.
# ============================================================================
# _type_calls_by_context($graphs): A CALL INFERENCE LEFT UNTYPED is what its
# context makes it. A sub's result in scalar context is a Scalar and in list
# context a List, whatever the sub is: the widest type that is true, as `@_`
# is an Array whatever its elements are. Inference leaves one when the callee
# returns what its caller handed it and the caller's argument is untyped
# (t/test.pl's `_ok($pass, ...)` called from `is` with its own parameter).
# A call in any other context stays untyped, and the assertion names it.
sub _type_calls_by_context ($graphs) {
    for my $g (values %$graphs) {
        next unless $g;
        for my $n ( $g->nodes->@* ) {
            next unless $n->operation eq 'Call' && _stamp_is_absent($n);
            next unless ( $n->can('dispatch_kind') ? $n->dispatch_kind // '' : '' ) =~ /\A(?:direct|method|indirect)\z/;
            my $want = $n->can('want') ? $n->want // '' : '';
            $n->set_stamp( $want eq 'list' ? 'List' : 'Scalar' ) if $want =~ /\A(?:scalar|list)\z/;
        }
    }
    return;
}

sub _assert_value_nodes_are_typed ($graphs) {
    my @untyped;
    for my $gname (sort keys %$graphs) {
        my $g = $graphs->{$gname} or next;
        for my $node ($g->nodes->@*) {
            next unless $node isa Chalk::IR::Value;
            next if defined $node->stamp;
            push @untyped, sprintf('%s in %s (%s)',
                $node->operation, $gname, $node->id);
            last if @untyped >= 5;   # naming five is enough to diagnose
        }
        last if @untyped >= 5;
    }
    return unless @untyped;

    die "IR: analysis finished with untyped Value node(s) -- every node that "
      . "DEFINES a value must carry a type by the end of the pipeline, so "
      . "lowering can rely on it: @untyped\n";
}

# _is_narrowed($repr) — has this node COMMITTED to a representation?
#
# Not the same question as `defined $repr`, and the difference is the whole
# reason this exists. `Unknown` is how the producer says it could not type a
# value; it is a present answer that answers nothing. A pass asking "was this
# already decided, so I should leave it alone?" must say no to it.
#
# The two spellings agree today only because the wire-stamp seed below gates on
# %LOWERABLE_STAMP, which drops `Unknown` and leaves the field undef. That gate
# is removed in slice 3b (docs/plans/2026-08-24-loader-analysis-pipeline.md),
# at which point `defined` would start reading the producer's admission of
# ignorance as a committed type -- silently, since every such guard would just
# stop doing its work. The measured casualty is the OOB->Slot fix below: it
# would stop firing and corpus R9 would miscompile.
#
# The producer draws the same line (perl5-son FromOptree.pm:3100). It holds a
# Stamp object and so tests `$stamp->type ne 'Unknown'`; this field holds a
# plain string, so the test is against the string. If the field ever becomes a
# Stamp here too, this is the one site that changes.
# `Scalar` IS REFINABLE, and is excluded for the same reason `Unknown` is
# (2026-08-29). Both are answers that commit to nothing: `Unknown` is the
# lattice top, `Scalar` the top of the SCALAR SPINE -- what the join yields when
# nothing narrower was proven. A guard asking "was this already decided, so
# leave it alone?" must say no to both.
#
# This became live rather than theoretical when the producer started shipping
# `Scalar` for every un-narrowable Subscript (perl5-son 8c15e32: a subscript
# reads ONE slot, and one slot holds a scalar). Before that nothing produced a
# `Scalar` stamp, which is why Phase 3's G5 measured ZERO instances of the
# hazard and could not reproduce it. With it treated as committed, the three
# fixpoint guards (:1150, :1249, :1826) skip such a node PERMANENTLY and it can
# never reach `Int` even where the graph proves it.
#
# TERMINATION IS PRESERVED, which matters because this sub is the fixpoint's
# latch (pinned by ir/propagate-fixpoint-terminates.t, and Phase 3 proved that
# loosening it to "re-stamp whenever something changed" hangs the loop). The
# exemption is not that loosening: a refinement from `Scalar` is strictly
# DOWNWARD along a finite spine -- Scalar -> Str -> Num -> Int, at most three
# steps -- and every landing point IS a commitment, so the node stops being
# revisited. Pinned by ir/scalar-is-refinable.t.
sub _is_narrowed ($repr) {
    return false if !defined $repr;
    return false if $repr eq 'Unknown' || $repr eq 'Scalar';
    # A MAYBE[T] is refinable as Scalar is (2026-11-09): it is what a join
    # with Undef yields, and it can still narrow to T, one step down.
    return false if $repr =~ /\AMaybe\[/;
    return true;
}

# -----------------------------------------------------------------------
# _resolve_direct_calls(\%graphs) — attach each direct sub call's callee graph.
# A Call with dispatch_kind='direct' names its callee (fully-qualified, e.g.
# main::foo); resolve that name against the loaded graph set and stash the graph
# so the Call's repr can be stamped from the callee's Return value. Calls
# whose name has no matching graph (builtins, unresolved) are left as-is.
# _all_graph_nodes($g) -> ($g->nodes PLUS control-chain nodes), deduped by id.
# $g->nodes walks inputs from the returns' value only, so a Call embedded in an
# if CONDITION (`if (($x = foo(1)) == 1)`) -- reached via control_in, not the
# Return value chain -- is absent. The call-stamping passes must see it to type
# the Call result (and thus the `$x = foo(1)` Assign consuming it).
# %TIED: the tie Calls _rewrite_tied_scalars rewrote around (by refaddr):
# lowered as TIESCALAR on the class they name (Context's _lower_tie).
our %TIED;

# _rewrite_tied_scalars(\%graphs): a tie of a lexical scalar x to CLASS, where the tie is
# on its graph's straight line (no arm or loop holds it), and $x is one
# LexicalAccess nothing stores, refers to or unties: its read becomes
# CLASS's FETCH on the tie's object, and a tied() of x the object. One read at
# most -- each would run FETCH, and a method call is lowered once -- and
# only after the tie. tied() of what nothing ties is undef.
# _answer_sub_defined(\%graphs): B::SoN's `defined &NAME` asked where the program
# runs (SubDefined: its answer as compiled, and the graphs whose run may change
# it) IS that answer -- unless one of those graphs may run here (the loader's
# reach), or is a module sub B::SoN refused and a graph that runs calls, or is
# none the wire knows that a running graph calls (by its name, or a method of
# its short name -- a module B::SoN loads but does not follow, as Errno for %!):
# then refused by name. (A program's own subs are all
# loaded, so each counts as one that may run.)
sub _answer_sub_defined ($graphs) {
    my $factory = Chalk::IR::NodeFactory->new();
    no warnings 'once';
    my $run = \%Chalk::IR::Loader::RUN;
    my $refused = \%Chalk::IR::Loader::REFUSED;
    my $called = \%Chalk::IR::Loader::REFUSED_CALLED;
    my $wire = \%Chalk::IR::Loader::ON_WIRE;
    my $called_name = \%Chalk::IR::Loader::CALLED;
    for my $g (values %$graphs) {
        my @nodes = _all_graph_nodes($g);
        for my $q (grep { $_->operation eq 'SubDefined' } @nodes) {
            my ($by) = grep { $run->{$_} || $called->{$_} || !$wire->{$_} && !$refused->{$_} && ( $called_name->{$_} || $called_name->{ s{\A.*::}{}r } ) } $q->unless->@*;
            die "GAP: `defined &" . $q->name . "` may change as the program runs ($by may run)\n" if defined $by;
            my $k = $factory->make('Constant', const_type => 'boolean', value => ( $q->answer ? 1 : '' ));
            $k->set_stamp('Boolean');
            for my $c (grep { my $c = $_; grep { blessed($_) && refaddr($_) == refaddr($q) } $c->inputs->@* } @nodes) {
                $_ = $k for grep { blessed($_) && refaddr($_) == refaddr($q) } $c->inputs->@*;
                $k->add_consumer($c);
            }
        }
    }
    return;
}

sub _rewrite_tied_scalars ($graphs) {
    %TIED = ();
    my $factory = Chalk::IR::NodeFactory->new();
    my $is_call = sub ($n, $name) {
        $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'builtin' && ( $n->name // '' ) eq $name
    };
    my $back = sub ($n) {
        my $op = $n->operation;
        return $op =~ /\A(?:Region|Loop|Proj)\z/ ? $n->inputs->[0] : $n->can('control_in') ? $n->control_in : undef;
    };
    for my $g (values %$graphs) {
        my @nodes = _all_graph_nodes($g);
        my %tied_vars;
        TIE: for my $tie (grep { $is_call->($_, 'tie') } @nodes) {
            my ($var) = $tie->inputs->@*;
            next unless blessed($var) && $var->operation eq 'LexicalAccess' && ( $var->sigil // '$' ) eq '$';
            next if grep { $_->operation eq 'LexicalAccess' && ( $_->name // '' ) eq ( $var->name // '' )
                           && refaddr($_) != refaddr($var) } @nodes;
            # On the straight line: back to Start through no arm or loop.
            for (my $c = $tie->control_in; ; $c = $back->($c)) {
                next TIE unless blessed($c);
                last if $c->operation eq 'Start';
                next TIE if $c->operation =~ /\A(?:Proj|Region|Loop)\z/;
            }
            my $after = sub ($n) {
                for (my $c = $n; blessed($c); $c = $back->($c)) {
                    return 1 if refaddr($c) == refaddr($tie);
                    return 0 if $c->operation eq 'Start';
                }
                return 0;
            };
            # By the graph's nodes: a consumer list can miss a reader.
            my @readers = grep { my $c = $_; refaddr($c) != refaddr($tie)
                && grep { blessed($_) && refaddr($_) == refaddr($var) } $c->inputs->@* } @nodes;
            my @tieds = grep { $is_call->($_, 'tied') } @readers;
            my @reads = grep { !$is_call->($_, 'tied') } @readers;
            my $uses = 0;
            for my $r (@reads) { $uses += grep { blessed($_) && refaddr($_) == refaddr($var) } $r->inputs->@* }
            next if $uses > 1 || grep {
                $_->operation =~ /\A(?:Assign|Ref|CompoundAssign|Increment)\z/ || $is_call->($_, 'untie')
            } @reads;
            # Each statement the read, or a tied(), reaches runs after the tie.
            my (@q, %seen) = (@reads, @tieds);
            while (defined(my $n = shift @q)) {
                next if $seen{ refaddr($n) }++;
                if ($n->can('control_in') && blessed($n->control_in) || $n->operation eq 'If') {
                    next TIE unless $after->($n);
                    next;
                }
                next if $n->operation eq 'Phi';
                push @q, grep { blessed($_) } ( $n->consumers // [] )->@*;
            }
            $TIED{ refaddr($tie) } = 1;
            $tied_vars{ refaddr($var) } = $tie;
            for my $r (@reads) {
                my $fetch = $factory->make('Call', dispatch_kind => 'method', name => 'FETCH',
                    inputs => [$tie], want => 'scalar');
                $fetch->set_stamp('Scalar');   # FETCH's value, by its tag
                # Read as the variable was typed: its readers expect that.
                my $st = $var->stamp // 'Unknown';
                my $v = $fetch;
                if ($st ne 'Unknown' && $st ne 'Scalar') {
                    $v = $factory->make('Coerce', inputs => [$fetch], from_repr => 'Scalar', to_repr => $st);
                    $v->set_stamp($st);
                }
                $_ = $v for grep { blessed($_) && refaddr($_) == refaddr($var) } $r->inputs->@*;
                $var->remove_consumer($r);
                $v->add_consumer($r);
            }
        }
        # tied(): the tie's object, or undef where nothing ties it.
        for my $t (grep { $is_call->($_, 'tied') } @nodes) {
            my ($var) = $t->inputs->@*;
            next unless blessed($var) && $var->operation eq 'LexicalAccess';
            my $tie = $tied_vars{ refaddr($var) };
            next if !$tie && grep { $is_call->($_, 'tie') && refaddr($_->inputs->[0] // 0) == refaddr($var) } @nodes;
            my $v = $tie // do {
                my $u = $factory->make('Constant', const_type => 'undef', value => undef);
                $u->set_stamp('Undef');
                $u;
            };
            for my $c (grep { my $c = $_; grep { blessed($_) && refaddr($_) == refaddr($t) } $c->inputs->@* } @nodes) {
                $_ = $v for grep { blessed($_) && refaddr($_) == refaddr($t) } $c->inputs->@*;
                $v->add_consumer($c);
            }
            # (replaced, it reads nothing: B::SoN's memory version for it --
            # an external read's, wire v2 stage 7 -- would have it made)
            $t->set_mem_in(undef);
        }
    }
    return;
}

sub _all_graph_nodes ($g) {
    my %seen;
    my @out;
    for my $n ($g->nodes->@*, _control_chain_nodes($g)) {
        next unless blessed($n);
        push @out, $n unless $seen{ $n->id }++;
    }
    return @out;
}

# _attach_call_targets(\%graphs, $mop, $classes) — give each resolved direct Call its
# callee METAOBJECT.
#
# The MOP is Chalk's deliberate divergence from classic Sea of Nodes: a flat
# graph dissolves declarations into itself, while Chalk keeps metaobjects
# alongside so a consumer can ASK rather than pattern-match. Every sub-level
# scan in this file exists because the B::SoN path skipped that layer.
#
# Keyed by the callee's fully-qualified name (`main::f`), which is how the
# producer names the graph and how declare_sub records the metaobject.
# _attach_glob_bound_subs($graphs, $mop): `*name = sub { ... }` -- an
# EntryWrite of an AnonSub to `&name` -- makes the direct calls of `name`
# that FOLLOW it on the same graph's control chain calls of that sub. Only
# when nothing makes that less than certain: the one write of `&name` in the
# program, no sub declared by that name, and a body capturing nothing.
# Anything else is left as it was: refused by name.
sub _attach_glob_bound_subs ($graphs, $mop) {
    my (%writes, %calls);
    for my $gname (sort keys $graphs->%*) {
        for my $n (_all_graph_nodes($graphs->{$gname})) {
            if ($n->operation eq 'EntryWrite') {
                my ($t) = $n->inputs->@*;
                next unless blessed($t) && $t->operation eq 'EntryDef' && ( $t->sigil // '' ) eq '&';
                push $writes{ $t->package . '::' . $t->symbol }->@*, [$n, $gname];
            }
            push $calls{ $n->name // '' }->@*, [$n, $gname]
                if $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'direct' && !defined $n->target;
        }
    }
    for my $name (sort keys %writes) {
        my @w = $writes{$name}->@*;
        next unless @w == 1;
        my ($write, $wg) = $w[0]->@*;
        my $anon = $write->inputs->[1];
        next unless blessed($anon) && $anon->operation eq 'AnonSub' && $anon->sub;
        next if grep { blessed($_) && $_->operation eq 'CellParam' } _all_graph_nodes($anon->sub->graph);
        my ($pkg, $sym) = $name =~ /\A(.*)::([^:]+)\z/;
        my $cls = $mop->for_class($pkg);
        next if $cls && grep { $_->name eq $sym } $cls->subs;
        my $after_write = sub ($call) {
            my %been;
            for (my $c = $call->control_in; blessed($c); $c = $c->can('control_in') ? $c->control_in : undef) {
                return 1 if refaddr($c) == refaddr($write);
                return 0 if $been{ refaddr($c) }++;
            }
            return 0;
        };
        my @mine = grep { $_->[1] eq $wg && $after_write->($_->[0]) } ( $calls{$name} // [] )->@*;
        # Every call of the name must be one of these: a call elsewhere (another
        # sub, before the write) may run before the glob holds the code.
        next unless @mine && @mine == ( $calls{$name} // [] )->@*;
        $_->[0]->set_target($anon->sub) for @mine;
        $anon->set_glob_bound(1);
    }
    return;
}

# _type_calls_through_named_refs($graphs, $mop): a call through `\&name` --
# an indirect Call of Ref(Constant code) -- returns what that sub does. B::SoN
# stamps it Unknown, and a method returning it had no type (pvm 067).
sub _type_calls_through_named_refs ($graphs, $mop) {
    for my $gname (sort keys $graphs->%*) {
        for my $n (_all_graph_nodes($graphs->{$gname})) {
            next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'indirect'
                && ( $n->stamp // 'Unknown' ) eq 'Unknown';
            my ($ref) = $n->inputs->@*;
            next unless blessed($ref) && $ref->operation eq 'Ref';
            my ($code) = $ref->inputs->@*;
            next unless blessed($code) && $code->operation eq 'Constant' && ( $code->const_type // '' ) eq 'code';
            my ($pkg, $sym) = ( $code->value // '' ) =~ /\A(.*)::([^:]+)\z/ or next;
            my $cls = $mop->for_class($pkg) or next;
            my ($sub) = grep { $_->name eq $sym } $cls->subs or next;
            $n->set_target($sub);
            my @r = grep { blessed($_) && $_->operation eq 'Return' } ( $sub->graph->returns // [] )->@*;
            my %t = map { ( $_->inputs->[0] && $_->inputs->[0]->stamp // '' ) => 1 } @r;
            my ($t) = keys %t;
            $n->set_stamp($t) if keys %t == 1 && $t =~ /\A(?:Int|Num|Str|Boolean)\z/;
        }
    }
    return;
}

# _attach_formats($graphs, $mop): `write` is B::SoN's direct call of the
# format's graph, `main::__FORMAT__:main::STDOUT`, which names no sub. Only
# STDOUT's format, with no top-of-page format (perl prints that first) and no
# store into $~ or $^ (which pick another format).
sub _attach_formats ($graphs, $mop) {
    my @all = map { _all_graph_nodes($graphs->{$_}) } sort keys $graphs->%*;
    return if grep {
        $_->operation eq 'EntryWrite' && do {
            my ($t) = $_->inputs->@*;
            !( blessed($t) && $t->operation eq 'EntryDef' ) || ( $t->symbol // '' ) =~ /\A[~^]\z/;
        }
    } @all;
    my %sub;
    for my $n (@all) {
        next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'direct'
            && !defined $n->target;
        my $name = $n->name // '';
        next unless $name =~ /\A\w+::__FORMAT__:main::STDOUT\z/ && $graphs->{$name}
            && !grep { blessed($_) } $n->inputs->@*;
        # A FORMAT READING A LEXICAL: B::SoN drops the program's store into it
        # (`my $lex = "mine"` printed nothing). Left refused.
        next if grep { $_->operation eq 'LexicalAccess' } _all_graph_nodes($graphs->{$name});
        $n->set_target($sub{$name} //= Chalk::MOP::Sub->new(
            name => $name, class => $mop->for_class('main'),
            graph => $graphs->{$name}, params => ['@_'], uses_args => true));
    }
    return;
}

# _widen_shared_scalar_reads($graphs): a file lexical shared by name is one
# variable in every graph that names it, holding whatever was last stored --
# by any of them. B::SoN types a read from the stores IT sees in its own
# graph: the program's `my $x = 3` made a read Int though a sub (or a regex
# code block) stored "abc" (it printed 0). Each shared scalar read takes the
# join of its own type and every store into that name, from any graph.
sub _widen_shared_scalar_reads ($graphs) {
    my @all = map { _all_graph_nodes($graphs->{$_}) } sort keys $graphs->%*;
    my %stored;
    for my $n (grep { $_->operation eq 'Assign' } @all) {
        my ($t, $v) = $n->inputs->@[0, 1];
        next unless blessed($t) && $t->operation eq 'LexicalAccess' && $t->shared
            && ( $t->sigil // '' ) eq '$' && blessed($v);
        push $stored{ $t->symbol }->@*, $v->stamp // 'Unknown';   # static type
    }
    for my $n (grep { $_->operation eq 'LexicalAccess' && $_->shared && ( $_->sigil // '' ) eq '$' } @all) {
        my $kinds = $stored{ $n->symbol } or next;
        my $own = $n->stamp // 'Unknown';   # static type
        my $j = _join_repr($own, @$kinds);
        $n->set_stamp($j) if defined $j && $j ne $own;
    }
    return;
}

# _attach_autoload($graphs, $mop): a direct call of a sub no one defines runs
# its package's AUTOLOAD, with $AUTOLOAD set to the full name (pvm 409). Only
# when the program can define no sub at run time -- no string eval, require or
# do FILE, no store into a glob's code slot left unbound -- or perl would call
# what that defined instead.
sub _attach_autoload ($graphs, $mop) {
    my @all = map { _all_graph_nodes($graphs->{$_}) } sort keys $graphs->%*;
    return if grep {
        my $op = $_->operation;
        ( $op eq 'Coerce' && ( $_->to_repr // '' ) eq 'Code' )
        || ( $op eq 'Call' && ( $_->dispatch_kind // '' ) eq 'builtin'
             && ( $_->name // '' ) =~ /\A(?:require|do|dofile|entereval)\z/ )
        || ( $op eq 'EntryWrite' && do {
                my ($t, $v) = $_->inputs->@[0, 1];
                !( blessed($t) && $t->operation eq 'EntryDef' )
                || ( ( $t->sigil // '' ) eq '&'
                     && !( blessed($v) && $v->operation eq 'AnonSub' && $v->glob_bound ) )
             } )
    } @all;
    # $AUTOLOAD READ OUTSIDE AUTOLOAD is not ordered after the call that stores
    # it -- B::SoN does not put that call in memory -- so such a package's calls
    # stay refused.
    my %read_outside;
    for my $gname (sort keys $graphs->%*) {
        for my $n (_all_graph_nodes($graphs->{$gname})) {
            next unless $n->operation eq 'EntryDef' && ( $n->symbol // '' ) eq 'AUTOLOAD';
            $read_outside{ $n->package } = 1 if $gname ne $n->package . '::AUTOLOAD';
        }
    }
    for my $n (@all) {
        next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'direct'
            && !defined $n->target;
        my ($pkg) = ( $n->name // '' ) =~ /\A(.*)::[^:]+\z/ or next;
        next if $read_outside{$pkg};
        my $cls = $mop->for_class($pkg) or next;
        my ($auto) = grep { $_->name eq 'AUTOLOAD' } $cls->subs or next;
        $n->set_target($auto);
        $n->set_autoloads($n->name);
    }
    return;
}

# _type_run_time_method_calls($graphs, $mop): a method whose invocant's class
# is known only at run time (`$c = $c->prev` a loop carries) is dispatched
# among the package subs of its name. Made for a scalar, when every one of
# them returns a Scalar, the call is one -- untyped, it left the loop's merge
# Unknown and the next call on it had no class to dispatch by (pvm 204).
sub _type_run_time_method_calls ($graphs, $mop) {
    my %returns_scalar;
    for my $cls ($mop->classes) {
        for my $sub ($cls->subs) {
            my @r = grep { blessed($_) && $_->operation eq 'Return' } ( $sub->graph->returns // [] )->@*;
            my $all = @r && !grep { !( blessed($_->inputs->[0]) && ( $_->inputs->[0]->stamp // '' ) eq 'Scalar' ) } @r;
            push $returns_scalar{ $sub->name }->@*, $all ? 1 : 0;
        }
    }
    for my $gname (sort keys $graphs->%*) {
        for my $n (_all_graph_nodes($graphs->{$gname})) {
            # Made for a value: a call for nothing (`$o->set(1);`) has none to type.
            next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'method'
                && !defined $n->class_name
                && !_is_narrowed($n->stamp)
                && ( $n->want // '' ) !~ /\A(?:list|void)\z/ && ( $n->name // '' ) ne 'new';
            my $c = $returns_scalar{ $n->name // '' } or next;
            $n->set_stamp('Scalar') unless grep { !$_ } @$c;
        }
    }
    return;
}

# _type_calls_returning_self($graphs): a method whose every return is its
# `$self` returns an object (of its class: the invocant), so a call of it
# nothing typed is an Object -- a fluent `->add("a")->add("b")` dispatches on
# the result (pvm 243 247). B::SoN leaves `$self` Unknown.
sub _type_calls_returning_self ($graphs) {
    for my $gname (sort keys $graphs->%*) {
        for my $n (_all_graph_nodes($graphs->{$gname})) {
            next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'method'
                && ( $n->stamp // 'Unknown' ) eq 'Unknown';
            my $t = $n->target;
            # A CLASS'S method: its `$self` is the class's object. A package
            # sub's `my $self = shift` is a blessed reference, dispatched by
            # its bless -- not this (a blessed-hash fluent call went invalid IR).
            next unless blessed($t) && $t isa Chalk::MOP::Method;
            my $g = $t->can('graph') ? $t->graph : undef;
            next unless $g && $g->can('returns');
            my @r = grep { blessed($_) && $_->operation eq 'Return' } $g->returns->@*;
            next unless @r && !grep {
                my $v = $_->inputs->[0];
                !( blessed($v) && $v->operation eq 'LexicalAccess' && ( $v->symbol // '' ) eq 'self'
                   && ( $v->sigil // '' ) eq '$' )
            } @r;
            $n->set_stamp('Object');
            # ...and the method's own signature: a class method is emitted as a
            # function whose return type is its metaobject's.
            narrow_return_type( $t, 'Object' )
                if $t->can('set_return_type') && ( $t->return_type // 'Unknown' ) eq 'Unknown';
        }
    }
    return;
}

# _class_of_self_chains(\%graphs, $mop): `C->new->add(1)->add(2)` -- a
# method with no class_name whose invocant is a `class` method of C that
# returns its $self is a method of C too. B::SoN names a class only from a
# constructor (what another method returns is not its class); this is the
# one case where it is, and it is resolved to a fixpoint, link by link.
sub _class_of_self_chains ($graphs, $mop) {
    my $returns_self = sub ($m) {
        my $g = blessed($m) && $m isa Chalk::MOP::Method && $m->can('graph') ? $m->graph : undef;
        return 0 unless $g && $g->can('returns');
        my @r = grep { blessed($_) && $_->operation eq 'Return' } $g->returns->@*;
        return @r && !grep {
            my $v = $_->inputs->[0];
            !( blessed($v) && $v->operation eq 'LexicalAccess' && ( $v->symbol // '' ) eq 'self'
               && ( $v->sigil // '' ) eq '$' )
        } @r;
    };
    my $changed = 1;
    while ($changed) {
        $changed = 0;
        for my $gname (sort keys $graphs->%*) {
            for my $n (_all_graph_nodes($graphs->{$gname})) {
                next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'method'
                    && !defined $n->class_name && $n->can('set_class_name');
                my $inv = $n->inputs->[0];
                next unless blessed($inv) && $inv->operation eq 'Call'
                    && ( $inv->dispatch_kind // '' ) eq 'method' && defined $inv->class_name
                    && $returns_self->($inv->target);
                my $c = $inv->class_name;
                my $cls = $mop->for_class($c) or next;
                $n->set_class_name($c);
                my $m = $cls->find_method($n->name // '');
                $n->set_target($m) if $m && !defined $n->target;
                $changed = 1;
            }
        }
    }
    return;
}

sub _attach_call_targets ($graphs, $mop) {
    my %anon;   # one metaobject per anonymous body, however many calls name it
    for my $gname (sort keys $graphs->%*) {
        for my $node (_all_graph_nodes($graphs->{$gname})) {
            # A SORT'S COMPARATOR is a body like an anonymous sub's.
            if ($node->operation eq 'Call' && $node->can('sort_cmp_body') && defined $node->sort_cmp_body
                    && !defined $node->sort_cmp_sub && $graphs->{ $node->sort_cmp_body }) {
                my $cname = $node->sort_cmp_body;
                $node->set_sort_cmp_sub($anon{$cname} //= Chalk::MOP::Sub->new(
                    name => $cname, class => $mop->for_class('main'),
                    graph => $graphs->{$cname}, params => ['@_'], uses_args => true));
            }
            # A CODE REFERENCE KNOWS ITS SUB: an indirect call that reaches it
            # runs that sub -- the same metaobject a direct Call naming it has.
            if ($node->operation eq 'AnonSub' && !defined $node->sub) {
                my $cname = $node->name // '';
                $node->set_sub($anon{$cname} //= Chalk::MOP::Sub->new(
                    name => $cname, class => $mop->for_class('main'),
                    graph => $graphs->{$cname}, params => ['@_'], uses_args => true))
                    if $graphs->{$cname};
                next;
            }
            next unless $node->operation eq 'Call'
                && $node->can('dispatch_kind')
                && $node->can('set_target')
                && !defined $node->target;

            my $kind = $node->dispatch_kind // '';

            # METHOD dispatch. The Call already knows its statically-resolved
            # class; the method itself is found by asking the CLASS, whose
            # find_method walks the superclass chain -- so an inherited call
            # lands on the DECLARING class's metaobject. Chalk::MOP::find_method
            # would answer too, but by scanning `values %classes` in hash order
            # and returning the first name match: a guess, not a resolution.
            #
            # `new` is the backend-synthesized constructor -- no metaobject
            # exists for it -- and a `:reader` accessor is synthesized too. Both
            # are legitimately target-less; only a genuine method resolves here.
            if ($kind eq 'method') {
                my $cls = defined $node->class_name
                    ? $mop->for_class($node->class_name) : undef;
                my $m = $cls ? $cls->find_method($node->name // '') : undef;
                # A PACKAGE'S METHOD IS ITS SUB: blessed-hash OO declares no
                # `method`, so a name the class does not know as one is the
                # package sub of that name, if it has one (not inherited).
                ($m) = grep { $_->name eq ( $node->name // '' ) } $cls->subs
                    if !$m && $cls;
                # ...or its parents' (`use parent`, a constant @ISA). A
                # `X::SUPER::m` starts at X's parent -- X the package the
                # call was compiled in.
                if (!$m) {
                    my ($want, $start) = ($node->name // '', $cls);
                    if ($want =~ /\A(.+)::SUPER::(\w+)\z/) {
                        my $x = $mop->for_class($1);
                        ($want, $start) = ($2, $x ? $x->superclass : undef);
                        $m = $start->find_method($want) if $start;
                    }
                    else { $start = $cls ? $cls->superclass : undef }
                    for (my $c = $start; $c && !$m; $c = $c->superclass) {
                        ($m) = grep { $_->name eq $want } $c->subs;
                    }
                }
                $node->set_target($m) if $m;
                next;
            }

            next unless $kind eq 'direct';

            # AN ANONYMOUS SUB HAS A GRAPH AND NO SUB RECORD: B::SoN records
            # only named subs, and `main::__PROGRAM__::__ANON__:1:2` would not
            # split below anyway. The Call names its callee graph exactly, so
            # the graph is the metaobject's source -- the producer's own
            # resolution does the same (B::SoN _callee_return_type).
            my $cname = $node->name // '';
            # (AN EVAL STRING'S COMPILED BODY, `::__EVAL__:LINE:N`, is one too.)
            if ($cname =~ /::__(?:ANON|EVAL)__:\d+:\d+\z/ && $graphs->{$cname}) {
                $node->set_target($anon{$cname} //= Chalk::MOP::Sub->new(
                    name => $cname, class => $mop->for_class('main'),
                    graph => $graphs->{$cname}, params => ['@_'], uses_args => true));
                next;
            }

            # A CLASS'S FIELD SETUP, called by its constructor or a
            # subclass's setup.
            if ( $cname =~ /\A(.+)::__INITFIELDS\z/ && $graphs->{$cname} ) {
                my $pc = $mop->for_class($1);
                $node->set_target( $pc && $pc->field_setup
                    // die "GAP: direct call to '$cname', which is no class's field setup\n" );
                next;
            }

            # A FIELD'S DEFAULT OR AN ADJUST BLOCK, called by its class's
            # constructor: the metaobject whose graph it is (a method of no
            # parameters, the object first).
            if ( $cname =~ /\A(.+)::__(DEFAULT|ADJUST)_\d+\z/ && ( my $pg = $graphs->{$cname} ) ) {
                my ( $pc, $what ) = ( $mop->for_class($1), $2 );
                my ($ph) = grep { refaddr( $_->graph // 0 ) == refaddr($pg) }
                    !$pc ? () : $what eq 'DEFAULT' ? ( grep { defined } map { $_->initializer } $pc->fields ) : $pc->adjust_blocks;
                die "GAP: direct call to '$cname', which no field default or ADJUST block of its class is\n" unless $ph;
                $node->set_target($ph);
                next;
            }

            my ($cls_name, $sub_name) = ($node->name // '') =~ /^(.*)::([^:]+)$/;
            my $cls = defined $cls_name ? $mop->for_class($cls_name) : undef;
            my ($sub) = $cls
                ? (grep { $_->name eq $sub_name } $cls->subs)
                : ();
            # A METHOD OF A CLOSED CLASS called direct (B::SoN: `$self->m` where
            # nothing subclasses the class): its own method, the object first.
            if (!$sub && $cls && $mop->was_declared($cls_name)) {
                my ($m) = grep { $_->name eq $sub_name } $cls->methods;
                if ($m) { $node->set_target($m); next }
            }

            if ($sub) {
                # A CALL OF A SUB WITH A COPY FOR ITS CONTEXT (Chalk::IR::Loader's
                # CONTEXT_COPY) runs that copy.
                my $want = $node->can('want') ? $node->want // '' : '';
                my $copy = ( $Chalk::IR::Loader::CONTEXT_COPY{ $node->name // '' } // {} )->{$want};
                if (defined $copy && $graphs->{$copy}) {
                    $sub = $anon{$copy} //= Chalk::MOP::Sub->new(
                        name => $sub->name, class => $cls, graph => $graphs->{$copy},
                        params => $sub->params, uses_args => $sub->uses_args,
                        signature => $sub->signature, return_type => $sub->return_type,
                        context => $want);
                    # The call is this site's alone: a list-context one is typed
                    # as the list it is.
                    $node->set_stamp('List')
                        if $want eq 'list' && $Chalk::IR::Loader::CONTEXT_COPY_EVAL{$copy};
                }
                $node->set_target($sub);
                next;
            }

            # NO METAOBJECT. That is fine for a genuinely unresolvable callee (a
            # builtin, or a package outside the emission filter) -- those have no
            # graph either, and the backend's own GAP names them.
            #
            # But a callee with a resolved GRAPH and no metaobject is a
            # DISAGREEMENT between the two halves of the wire, and it is
            # reachable: the producer writes $graphs->{$full_name}
            # UNCONDITIONALLY and only then calls _record_sub, which returns
            # early for a `method` CV and for a `:reader` accessor. Measured --
            # `Widget::go($w)` on a class method gives rg=SET, target=UNDEF.
            #
            # The backend now resolves THROUGH the metaobject, so this would
            # surface there as "an unknown or builtin sub" -- actively wrong,
            # since the sub is neither. Say what is really true, here, where both
            # facts are in hand.
            # NO METAOBJECT. Quiet for a callee that is not the program's own
            # code -- a builtin, or an ambient module sub perl loaded along the
            # way (Carp::ret_summary and friends have a graph but deliberately
            # no sub record: B::SoN keys that on CV->FILE eq $0). Those simply
            # are not callable here, and the backend's own GAP says so.
            #
            # LOUD when the class IS in the MOP but the sub is not: that is a
            # genuine disagreement between the two halves of the wire, and it is
            # reachable -- the producer writes the graph unconditionally, then
            # _record_sub returns early for a `method` CV and for a `:reader`
            # accessor. Measured: `Widget::go($w)` on a class method gives a
            # graph with no metaobject. Resolving through the metaobject would
            # otherwise report "an unknown or builtin sub", which is wrong.
            die "GAP: direct call to '" . ($node->name // '?') . "' names class "
              . "'$cls_name', which IS in the MOP, but no sub '$sub_name' is "
              . "recorded on it. A `method` or `:reader` CV is emitted as a "
              . "graph but deliberately not recorded as a sub "
              . "(B::SoN::_record_sub's early returns), so it cannot be called "
              . "in sub form."
                #
                # `$mop->was_declared` is load-bearing: Chalk::MOP's
                # ADJUST seeds class `main` on EVERY load, so its presence in
                # the MOP is NOT evidence the wire declared it. Without this,
                # a wire carrying subs and no `classes` key (the two are
                # independent) made every top-level sub call look like a class
                # contradicting itself, and the loader died on a program shape
                # it had loaded a commit earlier. Only a class the wire
                # actually DECLARED can contradict itself.
                if $cls
                && $mop->was_declared($cls_name)
                && exists $graphs->{ $node->name // '' };
        }
    }
    return;
}

# return_reading_for_want($return, $want) -> the input a callsite takes
#
# A list-returning sub carries TWO readings, because it is compiled once and
# cannot see its caller's context: perl leaves entersub's context slot empty
# for a call in last-operand position, which is the same fact that makes
# `wantarray` a runtime function.
#
#   Return inputs[0]   the LIST reading: all N values
#   Return inputs[1]   the SCALAR reading, or absent
#
# The producer has already applied the collapse rule, so the whole job here is
# picking the slot. THE RULE IS NOT "last element" AND NOT "count" -- measured
# against perl 5.42.0:
#
#   sub lit { return (10,20,30) }             my $s = lit()  -> 30
#   sub agg { my @a=(10,20,30); return @a }   my $s = agg()  ->  3
#   sub mix { my @x=(10,20); return (99,@x) } my $s = mix()  ->  2
#
# `mix` discriminates: the last ELEMENT of the flattened list is 20 where perl
# says 2. It is the comma operator's rule -- the last OPERAND read in scalar
# context, recursively -- and getting it wrong here would be a well-formed
# graph computing a wrong number.
#
# AN UNDEF $want IS A REAL STATE, NOT MISSING DATA. It means perl left the
# context slot empty (the last-operand case, whose context arrives at runtime
# from the caller's frame), so it must not be read as "scalar". The LIST
# reading is the sound default: it carries all N values, so nothing a later
# collapse needs has been discarded.
#
# A callee with only ONE reading answers every context from it -- `return @a`
# needs no second face, because the container already answers both readings
# (its scalar reading is its length).
sub return_reading_for_want ($return, $want) {
    return undef unless defined $return;

    my $list_reading = $return->value();

    return $list_reading unless defined $want && $want eq 'scalar';

    my $scalar_reading = $return->can('scalar_value')
        ? $return->scalar_value()
        : undef;

    return defined $scalar_reading ? $scalar_reading : $list_reading;
}

# _stamp_is_absent($node) -> has inference not REACHED this node at all?
#
# A DIFFERENT QUESTION FROM `_is_narrowed`, and the difference is the whole
# reason this exists rather than reusing it. Measured:
#
#     _is_narrowed(undef)   = false      _is_narrowed(None)    = true
#     _is_narrowed(Unknown) = false      _is_narrowed(Int)     = true
#
# `_is_narrowed` asks "has this node COMMITTED to an answer?", so it groups
# absence with `Unknown` -- correct for a fixpoint latch, wrong here. A site
# that seeds a value must fire ONLY on absence: `Unknown` is a real stamp
# meaning inference ran and failed, and overwriting it with bottom would move a
# node from top to bottom on no evidence. That is the "preempt a source"
# mistake, and it is exactly what `!_is_narrowed` would have done here.
#
# Reads `stamp`, not the deprecated `representation` alias -- same storage, and
# the axis this actually asks about is the TYPE.
sub _stamp_is_absent ($node) {
    return !defined $node->stamp;
}

sub _resolve_direct_calls ($graphs, $pkg_methods_only = 0, $per_context = 0) {
    for my $gname (sort keys $graphs->%*) {
        for my $node (_all_graph_nodes($graphs->{$gname})) {
            # A PACKAGE SUB CALLED AS A METHOD is a direct call too (its
            # target a Chalk::MOP::Sub): typed by what its body returns.
            my $pkg_method = $node->operation eq 'Call' && $node->can('dispatch_kind')
                && ($node->dispatch_kind // '') eq 'method'
                && $node->can('target') && blessed($node->target)
                && $node->target->isa('Chalk::MOP::Sub');
            next unless $node->operation eq 'Call'
                && $node->can('dispatch_kind')
                && (($node->dispatch_kind // '') eq 'direct' || $pkg_method);
            next if $pkg_methods_only && !$pkg_method;
            # THE EDGE FIRST. `target` is the callee metaobject and it holds
            # the callee graph -- the same object the name lookup returns
            # (asserted by refaddr in ir/resolve-direct-calls-reads-the-edge.t),
            # reached without the Map<String,Graph> the T1 contract retires.
            #
            # The name read stays as the PRE-MOP BOOTSTRAP, and only that.
            # `run` calls this pass twice; the first call precedes
            # _attach_call_targets (which cannot run before _replay_classes
            # seals the MOP), so at that call every direct Call has `target`
            # undef. Measured: that first pass is where most direct-call result
            # stamps come from, and ir/llvm-class-sub-define.t fails without
            # it. The name read retires when _attach_call_targets can precede
            # the first resolve.
            my $callee
                = ( $node->can('target')
                    && $node->target
                    && $node->target->can('graph')
                    && $node->target->graph )
                or next;

            # Stamp the Call's repr from the callee's Return value, so the
            # backend and the shape contract see the call result's type. The
            # callee's single Return input[-1] is its result value.
            # THE CALLEE'S RETURN IS THE AUTHORITATIVE SOURCE for a direct
            # call's type, so this runs even when the Call already carries a
            # stamp -- but only ever to move it DOWN the lattice, to a strict
            # subtype of what it holds.
            #
            # An `unless (_is_narrowed(...))` guard here froze the FIRST answer.
            # This pass runs inside a fixpoint whose earlier rounds narrow the
            # callee's own body (a `shift @_` read seeded from the callsite,
            # then a vacuous Coerce retired above it), so the first round stamps
            # from a callee that has not settled yet. Measured on F5's fixture:
            # main::f's body reached `Add :Int` while its one callsite still
            # read `Call :Num`, one link apart, both derived from the same
            # retired edge -- and the corpus specs for nine cases pin the Int.
            #
            # DOWNWARD ONLY, and that is what keeps this from being the
            # "preempt a source" mistake. A Call is not typed by its consumer
            # here; it is typed by its own callee, which the type rules already
            # name as its authority. Refusing to move sideways or up means a
            # callee that legitimately widens (a second callsite forcing a join)
            # cannot be silently overwritten by a stale narrower reading.
            my ($ret) = grep {
                blessed($_) && $_->can('operation')
                    && $_->operation eq 'Return'
            } $callee->returns->@*;
            # ->value() is inputs[0]. Reading [-1] stamped every
            # list-returning sub's callsites from its SCALAR face --
            # the same bug bson hit in _graph_return_type (7b26a89).
            # IN A PER-CONTEXT COPY a scalar-context call takes the scalar face
            # where the Return has one -- the reading lowering uses
            # (return_reading_for_want). Elsewhere the list face, as before.
            my $val = !$ret ? undef
                : $per_context ? return_reading_for_want($ret, $node->can('want') ? $node->want : undef)
                : $ret->value();
            # (A package `new` returning a Scalar -- an element, say -- is
            # that, not the Object B::SoN stamped.)
            if ($val && ( _is_narrowed($val->stamp)
                    || $pkg_method && ( $node->stamp // '' ) eq 'Object' && ( $val->stamp // '' ) eq 'Scalar'
                    # A per-context copy's call, left untyped by the loader,
                    # takes its face's type, Scalar included.
                    || $per_context && _stamp_is_absent($node) && !_stamp_is_absent($val) && $val->stamp ne 'Unknown' )) {
                my $have = $node->stamp;
                my $want = $val->stamp;
                # B::SoN stamps any `->new` Object, a class's instance; a
                # package's `new` returns what its body does (a blessed ref,
                # or anything else -- `return $o{ix}`).
                $node->set_stamp($want)
                    if !_is_narrowed($have)
                    || ($have ne $want
                        && Chalk::Grammar::Perl::TypeLibrary::is_subtype($want, $have))
                    || ($pkg_method && $have eq 'Object');
            }
            # (An Unknown stamp is the producer saying nothing typed it -- no
            # answer either, for a self-call that cannot be typed but by this.)
            elsif ( ( _stamp_is_absent($node) || ( $node->stamp // '' ) eq 'Unknown' )
                    && refaddr($callee) == refaddr($graphs->{$gname}) ) {
                # A SELF-RECURSIVE CALL CONTRIBUTES BOTTOM, NOT ABSENCE.
                #
                # `sub fib { my $n = shift; $n < 2 ? $n : fib($n-1) + fib($n-2) }`
                # has a cycle with no entry point: this Call is typed from its
                # callee's Return value, and for a self-call that value is the
                # very ternary being computed. Nothing propagates, so the Add
                # above it, the ternary, and the Return all stay unstamped and
                # the backend refuses with "Add node has no representation".
                #
                # WHICH ELEMENT the arm contributes decides the whole question,
                # and the three candidates behave differently:
                #
                #   absence   the merge BAILS (:2085 skips any undefined input)
                #   Unknown   TOP, and it ABSORBS -- join(Unknown,Int) is
                #             Unknown, so the base case's Int is computed and
                #             then discarded
                #   None      BOTTOM, the join IDENTITY -- join(None,Int) is
                #             Int, so the base case decides
                #
                # `None` is right, and this is not a new rule: join_types
                # documents it for exactly this case (TypeLibrary.pm:383) --
                # "None is the identity (T join None == T), which is what lets a
                # recursive function type from its base case: the recursive arm
                # contributes None on the first pass". The identity element
                # existed and was documented for this use; it simply had no
                # producer.
                #
                # SELF-recursion only, compared by graph identity the way
                # _arg_is_self_call does. A call to a DIFFERENT sub that has not
                # typed yet is a node inference has not reached, and stamping it
                # bottom would claim the callee returns nothing rather than
                # admitting the pass is unfinished. This pass runs inside a
                # fixpoint, so that call resolves on a later round.
                #
                # ONLY WHEN ABSENT (`!defined`), so this never overwrites an
                # answer. `None` is the weakest claim in the lattice and joins
                # away against anything, but a later round CAN narrow this node
                # via the branch above -- which is the fixpoint working, not a
                # conflict.
                #
                # FIRST ITERATION, NOT A GENERAL SOLUTION. This types the
                # one-typed-arm-plus-one-recursive-arm shape. Mutual recursion
                # where no arm types on the first pass still needs real
                # iteration to a fixpoint.
                $node->set_stamp('None');
            }
        }
    }
    return;
}

# -----------------------------------------------------------------------
# _seed_direct_call_arg_reprs(\%graphs) -> count of nodes newly stamped.
#
# A callee compiled in isolation reads its Nth positional argument via a
# `shift @_` (Call(builtin,shift) over ArgsSource), which has no type on
# its own -- so an expression over it (`shift + 1`) stays untyped and the
# backend's NO-REPR guard would fire. The type is known at the CALL site: it is
# the argument's repr. Stamp the callee's single `shift @_` read with the
# resolved call's argument repr so the universal propagation carries the type
# into the callee body (and then to the Call result via _resolve_direct_calls'
# return-value stamp). Only the sound single-`shift`, single-argument shape is
# seeded (the backend inlines exactly that shape; other @_ shapes GAP there).
# Run inside the repr fixpoint: a callee-of-a-callee is typed once its own
# callee's shift is stamped on a prior pass.
# _arg_is_self_call($arg, $callee) -> bool. Is this argument the RESULT of a
# direct call into $callee itself? Then its repr is $callee's own return type,
# not an independent measurement of what a caller passes in, and seeding
# $callee's argument read from it closes a cycle. `f(f(1))` is the shape.
#
# Compared by graph identity (refaddr), not by name: the callee handle is the
# one the loader resolved for both Calls, so the same sub is the same object.
sub _arg_is_self_call ($arg, $callee) {
    return false unless blessed($arg) && $arg->operation eq 'Call';
    return false unless $arg->can('dispatch_kind')
        && ($arg->dispatch_kind // '') eq 'direct';
    return false unless $arg->can('target') && $arg->target;
    my $arg_callee = $arg->target->graph or return false;
    return refaddr($arg_callee) == refaddr($callee) ? true : false;
}

sub _seed_direct_call_arg_reprs ($graphs) {
    my $stamped = 0;

    # GATHER, then stamp. The callee's argument read is ONE node shared by
    # every callsite, so it can carry only one stamp and that stamp has to be
    # true of every value that reaches it. Stamping inline made it whichever
    # callsite the walk happened to reach first: measured on
    # `sub g { my $x = shift; return $x } g(1); g("hello")`, source order
    # alone selected between two different wrong answers -- the reversed order
    # stamped the read `Int` and left the Str-argument Call carrying an Int
    # stamp, which is the unsound direction.
    #
    # So the sweep below only COLLECTS: read node => the reprs arriving at it,
    # keyed by refaddr because the read is a shared singleton reached through
    # `$node->target->graph`. The join and the single stamp happen after.
    #
    # TERMINATION. `_is_narrowed` is this fixpoint's termination latch (pinned
    # by ir/is-narrowed-guards.t and ir/propagate-fixpoint-terminates.t), and
    # loosening it to "re-stamp whenever something changed" is what hangs the
    # loop. What replaces it here is not looser: the existing stamp is folded
    # INTO the join, so a stamp only ever moves UP the lattice, and the
    # lattice is finite with `Unknown` at the top. A node can therefore be
    # re-stamped only finitely often, and `$stamped` counts only real moves.
    my %pending;    # refaddr(read) => { node => $n, reprs => [...], self => [...] }

    # $self_arm marks an arm whose repr is NOT an independent measurement: the
    # argument at that callsite is a direct Call into the very callee whose
    # argument read we are seeding, so its stamp IS that callee's return type,
    # which this seed is in the middle of deriving. See the join below.
    my $collect = sub ($read, $repr, $self_arm = false) {
        my $slot = $pending{ refaddr($read) }
            //= { node => $read, reprs => [], self => [] };
        push $slot->{ $self_arm ? 'self' : 'reprs' }->@*, $repr;
        return;
    };

    for my $gname (sort keys $graphs->%*) {
        for my $node (_all_graph_nodes($graphs->{$gname})) {
            next unless $node->operation eq 'Call'
                && $node->can('dispatch_kind')
                && $node->can('target') && $node->target;

            # A METHOD'S PARAMETERS ARE SEEDED THE SAME WAY A SUB'S ARE. The
            # question this pass answers -- "what type reaches parameter N,
            # joined over every callsite?" -- does not depend on how the callee
            # was dispatched, and the Parameter-by-index arm below is already
            # exactly the right answer for a declared signature.
            #
            # It was gated to `direct` only, so `method just_arg($k) { $k }`
            # left $k at Unknown: nothing else constrains a parameter whose only
            # consumer is the Return. A parameter used in arithmetic got a type
            # from the join op instead and hid the gap -- which is why `$n + $k`
            # lowered while `$k` alone did not.
            my $kind = $node->dispatch_kind // '';
            next unless $kind eq 'direct' || $kind eq 'method';
            next if $kind eq 'method' && ($node->name // '') eq 'new';

            my @args = grep { blessed($_) } $node->inputs->@*;

            # THE INVOCANT IS NOT ARGUMENT ZERO. A method Call's inputs are
            # [invocant, arg0, ...], so seeding parameter 0 from inputs[0] would
            # stamp `$k` with the OBJECT's repr -- a type-shaped answer that was
            # never derived from anything the caller passes.
            shift @args if $kind eq 'method';
            next unless @args;

            # Find the callee's single positional argument read: either a
            # `shift @_` (Call builtin shift over ArgsSource) or a `$_[0]`
            # subscript (Subscript over Constant("_") at index 0). Both bind the
            # first argument; stamp whichever the callee uses.
            my $callee = $node->target->graph;

            # A DECLARED SIGNATURE stamps by INDEX, and is not capped at one
            # argument the way the `shift @_` / `$_[0]` recovery paths below
            # are. Those cap at one because multiple shifts hash-cons to a
            # single node and lose their order; a Parameter carries its index,
            # so parameter N pairs with argument N by construction.
            my %params;
            for my $n ($callee->nodes->@*) {
                next unless blessed($n) && $n->operation eq 'Parameter';
                $params{ $n->index } = $n;
            }

            # A PARAMETER PASSED ONWARD IS A PAD READ, NOT A Parameter NODE.
            # `method outer($k) { $self->inner($k) }` never consumes $k with an
            # operation, so the producer emits `LexicalAccess{varname:'$k'}` and no
            # Parameter node at all -- the loop above finds nothing to stamp and
            # the read reaches the backend with no representation.
            #
            # The BINDING is known even though the type is not: the declared
            # signature says which name is parameter N. Matching varname against
            # it is the same mechanism a `:reader` accessor's field read already
            # uses below (the (graph, varname) -> type walk), keyed on the
            # signature instead of a field.
            #
            # FILL A HOLE, NEVER PREEMPT A SOURCE. Only a pad read that is
            # genuinely untyped is collected; one that already carries a repr is
            # left alone, so `$self` keeps its Object stamp and a pad slot typed
            # by any other pass keeps that answer. The collected reprs go
            # through the SAME join as the Parameter arm, so a name reaching two
            # callsites with different types widens rather than picking one.
            my $meta = $node->target;
            if ($meta && $meta->can('params') && ref($meta->params) eq 'ARRAY') {
                my @decl = $meta->params->@*;
                for my $i (0 .. $#decl) {
                    # A METHOD'S params ARE RECORDS; A SUB'S ARE BARE NAMES.
                    # declare_sub passes the wire's `params` through unchanged
                    # (Analysis.pm:1769) and those are plain strings, while a
                    # method's come from method_signatures as
                    # {index,name,sigil}. This pass now runs for both dispatch
                    # kinds, so it meets both -- reading `{name}` off a string
                    # died with "Can't use string as a HASH ref".
                    my $d = $decl[$i];
                    my $pname = ref($d) eq 'HASH' ? $d->{name} : $d;
                    defined $pname && length $pname or next;
                    next if exists $params{$i};   # a real Parameter node wins
                    my $arg  = $args[$i]                    or next;
                    my $repr = $arg->stamp         or next;
                    for my $n ($callee->nodes->@*) {
                        next unless blessed($n)
                                 && $n->operation eq 'LexicalAccess'
                                 && $n->name() eq $pname;
                        # A HOLE IS `Unknown` OR ABSENT, not merely undef.
                        # `defined ->stamp` reads Unknown as a
                        # committed answer and would skip the very case
                        # this fill exists for -- a forwarded parameter
                        # arrives stamped Unknown, not undef. _is_narrowed
                        # is the predicate the other guards use for
                        # exactly this question (pinned by
                        # ir/is-narrowed-guards.t, which caught this).
                        next if _is_narrowed($n->stamp);
                        $collect->( $n, $repr, _arg_is_self_call($arg, $callee) );
                    }
                }
            }

            if (%params) {
                for my $i ( sort { $a <=> $b } keys %params ) {
                    # A parameter with no matching argument is an arity
                    # mismatch; leave it untyped and let the backend GAP
                    # against the operation that needed a type, rather than
                    # guessing here.
                    my $arg = $args[$i] or next;
                    my $repr = $arg->stamp // next;
                    # A CALL IN THE CALLEE'S OWN BODY passing what is still
                    # Unknown (`fib($n - 1)`, untyped because $n is) is the
                    # same cycle a self call is: deferred, and counted once
                    # it resolves.
                    $collect->( $params{$i}, $repr,
                        _arg_is_self_call( $arg, $callee )
                        || ( $repr eq 'Unknown' && refaddr($graphs->{$gname}) == refaddr($callee) ) );
                }
                next;
            }

            my @reads = grep {
                my $n = $_;
                blessed($n) && $n->operation eq 'Call'
                    && $n->can('dispatch_kind')
                    && ($n->dispatch_kind // '') eq 'builtin'
                    && defined $n->name && $n->name eq 'shift'
                    && do {
                        my ($op) = grep { blessed($_) } $n->inputs->@*;
                        $op && $op->operation eq 'ArgsSource';
                    };
            } $callee->nodes->@*;
            unless (@reads) {
                # `$_[0]`: Subscript(ArgsSource, Constant(0), Mem).
                #
                # The container used to be a string Constant("_") -- the array
                # spelled as its own NAME -- so this had to match a literal.
                # With @_ as a node kind the container is simply that node.
                @reads = grep {
                    my $n = $_;
                    blessed($n) && $n->operation eq 'Subscript' && do {
                        my ($c, $i) = grep { blessed($_) } $n->inputs->@*;
                        $c && $c->operation eq 'ArgsSource'
                            && $i && $i->operation eq 'Constant' && $i->can('value')
                            && defined $i->value && $i->value eq '0';
                    };
                } $callee->nodes->@*;
            }
            next unless @reads == 1 && @args == 1;

            my $arg_repr = $args[0]->stamp // next;
            $collect->( $reads[0], $arg_repr,
                _arg_is_self_call( $args[0], $callee ) );
        }
    }

    # JOIN, then stamp once. The read's existing stamp joins in as another
    # arm, so this is monotone: the answer is always a supertype of what was
    # there. `_join_repr` is the lattice authority (TypeLibrary::join_types
    # folded), which is what makes `Int` and `Str` arrive at `Str` rather than
    # at whichever the walk saw first.
    #
    # Sorted by node id so the traversal order of `%pending` cannot reach the
    # output -- determinism, and the thing the order-independence assertion in
    # ir/direct-call-args-join-all-callsites.t pins.
    for my $slot (
        sort { $a->{node}->id cmp $b->{node}->id } values %pending )
    {
        my $read = $slot->{node};
        my $existing = $read->stamp;

        # A SELF-REFERENTIAL ARM IS NOT A SECOND CALLER'S MEASUREMENT. In
        # `f(f(1))` both callsites bind the SAME read: the inner passes
        # Constant(1) :Int, the outer passes the inner Call, whose stamp is
        # f's own return type. Joining them makes the read a function of
        # itself -- the outer arm is Num (the producer's honest widening of
        # an unresolved return), join(Int, Num) = Num, the body stays Num, the
        # inner Call is stamped Num from that body, and the next round joins
        # the same Num. The cycle is stable at the pessimistic answer and
        # nothing in the loop can descend out of it. Measured on subs.md F15:
        # every pass held `Call :Num  Call :Num  shift :Num`.
        #
        # So a self arm is DEFERRED, not dropped: it is used only when it is
        # the sole evidence (a genuinely recursive `sub f { f($n) }`, where
        # there is no independent caller and the widened reading is the only
        # honest answer). Once an independent arm exists, the read settles from
        # it, the body re-derives, and _resolve_direct_calls carries the
        # narrowed return to BOTH Calls -- the inner and the outer alike, which
        # is why the outer never needed its own arm.
        #
        # SOUNDNESS. Dropping an arm is the direction that could under-widen,
        # so it is worth being exact about why it cannot here: the omitted arm
        # is not a value flowing in from outside, it is this read's own answer
        # travelling around a cycle. Whatever the read settles to, the callee
        # returns a function of it, and that is what the outer call passes
        # back in -- so the arm is subsumed by the fixpoint rather than
        # ignored by it. The stamp is still checked against the callee on the
        # next round, and `_resolve_direct_calls` will only ever move a Call
        # DOWN, so an arm that genuinely demanded a wider read would leave the
        # Call unable to narrow rather than silently narrowing it.
        #
        # This is still FORWARD inference: the read is typed from its callers'
        # arguments, exactly as before. All that changed is which arms count as
        # a caller's independent argument.
        my @arms = $slot->{reprs}->@*;
        @arms = $slot->{self}->@* unless @arms;

        # TWO QUESTIONS, TWO OPERATORS. Both arms went through _join_repr,
        # which is right for one of them and wrong for the other.
        #
        #   ACROSS CALLSITES -- join. The read is ONE node shared by every
        #   caller, so its stamp must be true of all of them: `g(1); g("hello")`
        #   makes it Str, and anything narrower is unsound for one caller.
        #
        #   AGAINST THE PRIOR STAMP -- meet. That is not a caller. `Scalar` on
        #   a `shift @_` read records that NOTHING NARROWED IT YET, and
        #   join(Scalar, Int) = Scalar, so an absence of evidence outranked a
        #   measurement. The read never moved; the producer's
        #   Coerce[Scalar -> Num] stood; Add(Num, Int) joined to Num; and
        #   `sub f { my $x = shift; $x + 1 }` called once as f(10) returned Num
        #   where the corpus spec says Int. Int <: Num and the only call is
        #   f(Int), so f : Int -> Int (perigrin).
        my $from_sites = _join_repr(@arms);
        next unless defined $from_sites;

        # TERMINATION, and why this does not oscillate. The old comment named
        # folding $existing into the JOIN as this fixpoint's latch: stamps only
        # climb, the lattice is finite, so a node re-stamps finitely often.
        # Meeting descends instead, and mixing directions is how a fixpoint
        # alternates -- so the descent needs its own argument, not the absence
        # of the old one.
        #
        # It is the argument B::SoN's _infer_backward makes: fold the node's own
        # stamp INTO the meet, "so a later round cannot move the stamp
        # SIDEWAYS between two incomparable types and the loop need never
        # settle". `meet` is monotone downward over a finite lattice, `None` is
        # its bottom, and the `eq` guard below still refuses a no-op re-stamp,
        # so `$stamped` counts only real moves.
        my $narrowed = defined $existing
            ? Chalk::Grammar::Perl::TypeLibrary::meet_types($existing, $from_sites)
            : $from_sites;

        # `None` means the two are unrelated -- the prior stamp and the
        # callsites disagree with neither refining the other. That is a real
        # defect somewhere upstream, not something to paper over by picking
        # one; leave the stamp alone and let the backend GAP on whatever
        # consumes it.
        next unless defined $narrowed && $narrowed ne 'None';
        my $joined = $narrowed;

        # Only a real move counts. `$stamped` drives the caller's `while`, so
        # returning a nonzero for a no-op re-stamp is what would spin it.
        next if defined $existing && $existing eq $joined;
        $read->set_stamp($joined);
        $stamped++;
    }

    return $stamped;
}

# _coercion_exists($from, $to) -> bool. Is this conversion defined at all?
sub _coercion_exists ($from, $to) {
    return false if !defined $from || !defined $to;
    return ($_COERCIBLE_TO{$from} && $_COERCIBLE_TO{$from}{$to}) ? true : false;
}

# _required_operand_repr($op, $position) -> repr, or undef for "no opinion".
#
# The node's own contract first, then the source signature. A position with no
# answer is left alone: a missed coercion GAPs loudly downstream, whereas a
# guessed one is a silent wrong answer.
sub _required_operand_repr ($op, $position) {
    return $_NODE_OPERAND_REPR{$op}
        if exists $_NODE_OPERAND_REPR{$op};
    return Chalk::Grammar::Perl::TypeLibrary::operand_repr_for_ir_op($op, $position);
}

sub _insert_str_coercions ($graphs) {
    my $inserted = 0;
    for my $name (sort keys %$graphs) {
        my $g = $graphs->{$name} or next;
        # ONE FACTORY PER GRAPH, as _deserialize_graph's is. A node's identity
        # is its content hash over its inputs' ids, and ids are numbered per
        # graph -- so one factory for every graph handed f's Coerce(shift#2)
        # the node main had already made for Coerce(g(5)#2), and an inlined f
        # tested main's value (review of 4e1e9969).
        my $factory = Chalk::IR::NodeFactory->new();
        for my $node (_all_graph_nodes($g)) {
            next unless $node->can('operation');
            my $op = $node->operation;
            my $inputs = $node->inputs // next;
            for my $i (0 .. $inputs->$#*) {
                # Asked PER POSITION, because signatures are per position --
                # `substr(Str, Num, Num)` wants different types at different
                # operands, which a whole-node flag cannot express.
                my $want = _required_operand_repr($op, $i) // next;

                my $in = $inputs->[$i];
                next unless defined $in && ref $in && ref($in) ne 'ARRAY';
                next unless $in isa Chalk::IR::Value;
                # (a Print's handle is where it prints, not what)
                next if !$i && $op eq 'Print' && $node->has_filehandle;
                my $repr = $in->stamp;
                # undef repr: nothing established a type, so a coercion here
                # would be the guess the producer already declined to make.
                # The backend reports it against the operator, which names the
                # node that actually needs a type.
                next unless defined $repr;
                next if $repr eq $want;
                next if $in->isa('Chalk::IR::Node::Coerce');

                # A position that accepts a SET takes this repr as-is.
                next if Chalk::Grammar::Perl::TypeLibrary::accepts_operand_repr($op, $repr);

                # A COERCION IS A CONVERSION, NOT A SUBSUMPTION. Whether one
                # exists is a question about the PAIR -- is this conversion
                # defined? -- and NOT a question about the lattice. Int->Str is
                # legitimate because stringification is defined for an Int, not
                # because Int <: Str; Boolean->Str is equally legitimate even
                # though Boolean is a SIBLING of Str under Scalar and no subtype
                # relation holds in either direction.
                #
                # Keying this on subtyping was wrong twice over, both measured:
                # requiring `is_subtype($repr, $want)` un-lowered six cases
                # whose Boolean/Slot operands print perfectly well, and exempting
                # Str wholesale then un-lowered eight more by stringifying the
                # ArrayRef operand of `scalar @a`.
                #
                # The defined pairs are the ones _lower_coerce implements
                # (Context.pm _lower_coerce): Int<->Num, anything->Boolean,
                # Boolean->Num/Int, Undef->Int/Num, scalars->Str, Str->Num/Boolean.
                # Aggregates appear in NONE of them -- an ArrayRef reaching a
                # scalar position is a type error to report, not a missing
                # conversion to invent.
                next unless _coercion_exists($repr, $want);

                my $c = $factory->make('Coerce',
                    inputs    => [$in],
                    from_repr => $repr,
                    to_repr   => $want,
                );
                $c->set_stamp($want);
                $inputs->[$i] = $c;
                Chalk::IR::Node->edge_moved;
                $inserted++;
            }
        }
    }
    return $inserted;
}

# _narrow_unknown_coercions(\%graphs) -> count of Coerce nodes narrowed.
#
# A Coerce carrying from_repr 'Unknown' is a coercion whose SOURCE type was not
# determined when the node was built. 'Unknown' is the pessimistic top type
# (TypeScript's `unknown`, not its `any`): it holds any value but obliges the
# holder to NARROW it before use. This is that narrowing.
#
# The producer writes it for an unstamped operand, which is honest at its stage
# -- a direct call's result cannot be typed while the callee's graph may not
# exist yet. By the time this runs every repr fixpoint has completed and the
# operand usually carries a concrete repr, so the Coerce is REBUILT against it.
#
# Rebuilt, not mutated: from_repr is part of Coerce's content_hash (per
# typed-ir-representation.md, Coerce[Str->Num](x) and Coerce[Int->Num](x) are
# distinct nodes), so narrowing changes the node's IDENTITY. Mutating in place
# would leave a node whose hash no longer matches its contents, which breaks
# hash-consing. The consumer's input slot is repointed and the old Coerce is
# removed from its operand's consumer list, so no orphan is left listed as a
# reader of a node it no longer reads.
#
# An Unknown that CANNOT be narrowed is left alone deliberately: the backend
# then reports it as an inference failure naming the operand, which is the
# whole point of distinguishing Unknown from Scalar. A Scalar GAP means "this
# scalar type is not lowered"; an Unknown GAP means "nothing ever typed this".
sub _narrow_unknown_coercions ($graphs) {
    my $narrowed = 0;
    my @stale;      # consumers whose stamp was derived from a retired coercion

    for my $name (sort keys %$graphs) {
        my $g = $graphs->{$name} or next;
        # One factory per graph -- see _insert_str_coercions.
        my $factory = Chalk::IR::NodeFactory->new();
        for my $node (_all_graph_nodes($g)) {
            my $inputs = ($node->can('inputs') ? $node->inputs : undef) or next;

            for my $i (0 .. $inputs->$#*) {
                my $c = $inputs->[$i];
                # NOT just 'Unknown'. `Scalar` is equally un-narrowed -- the
                # top of the scalar spine, which has no single machine reading
                # -- and the producer emits Coerce[Scalar -> Num] directly for
                # a :param field's :reader. Narrowing only Unknown left every
                # such node to die in the backend for want of a Scalar arm.
                # _is_narrowed states the rule; both callers now use it.
                next unless blessed($c) && $c->isa('Chalk::IR::Node::Coerce');

                my $operand = ($c->inputs // [])->[0];
                next unless $operand isa Chalk::IR::Value;
                my $repr = $operand->stamp;

                # A STALE `from_repr` IS ALSO UN-NARROWED, even when it names a
                # real type. The gate here used to be `!_is_narrowed(from_repr)`
                # -- Unknown or Scalar only -- which is right for the case that
                # named this pass, but it skips a Coerce whose from_repr was
                # accurate when the producer wrote it and has since been
                # OUTRUN by its own operand. Measured on classes.md field-attrs:
                # the operand narrowed Num -> Int when the vacuous widenings
                # below it were retired, leaving `Coerce[Num -> Str]` reading an
                # Int. It lowers correctly (_lower_coerce reads the operand's
                # live representation and treats from_repr as a fallback), so
                # this is not a miscompile -- but the node then MISDESCRIBES
                # itself, and the corpus shape leg reads the node, so the spec's
                # `Coerce(Int -> Str)` could not match.
                #
                # Rebuilding is the same operation either way: mint a Coerce
                # whose from_repr is what the operand actually is.
                next if _is_narrowed($c->from_repr)
                    && defined $repr
                    && $repr eq $c->from_repr;

                # Still untyped: leave the Unknown in place so the backend can
                # report it. Narrowing to a guess here would recreate exactly
                # the bug this replaced.
                #
                # `Scalar` IS AN ANSWER HERE, though `_is_narrowed` says
                # otherwise -- and the difference matters. That predicate is a
                # FIXPOINT TERMINATION LATCH: it asks "could this stamp still
                # move?", and Scalar could, so it answers false. This site asks
                # a different question -- "do we know what the operand is?" --
                # and for a tagged cell we do: Scalar is a measured type with a
                # machine encoding (%Slot) and real coercions out of it
                # (Scalar -> Boolean, added when && over a tagged cell was
                # unblocked).
                #
                # Measured on logical.md L5d: the And's operand is Scalar and
                # its Coerce kept `from_repr=Unknown`, so the node MISDESCRIBED
                # itself and the corpus spec could not match. Not a miscompile
                # -- _lower_coerce reads the operand's live representation and
                # treats from_repr as a fallback -- but a node whose recorded
                # type disagrees with its operand is exactly what the shape leg
                # exists to catch.
                # A Maybe[T] is an answer for the same reason (2026-11-09).
                next unless _is_narrowed($repr)
                         || (defined $repr && $repr =~ /\A(?:Scalar\z|Maybe\[)/);

                # The operand is ALREADY the target type: the coercion is an
                # identity edge and the consumer can read the operand directly.
                #
                # ALSO RETIRED: a VACUOUS WIDENING. Once the operand narrows to
                # a SUBTYPE of the target and the consumer requires no
                # particular type at this position, the coercion converts a
                # value to a supertype nothing asked for -- and the result is
                # not merely redundant, it is WRONG on the type axis, because
                # the widened repr propagates. Measured on
                # `sub f { my $x = shift; $x * 2 }; f(10)`: the producer cannot
                # type `shift @_` so it emits Coerce[Scalar -> Num];
                # _seed_direct_call_arg_reprs then narrows the read to Int and
                # this pass rebuilt the node as Coerce[Int -> Num], leaving the
                # TARGET alone. Multiply(Num, Int) then joined to Num and every
                # callsite of f inherited Num where the corpus specs pin Int --
                # nine shape failures from one surviving edge (commit 92ffe890
                # diagnosed this and deferred it as "the functor's identity law,
                # unenforced").
                #
                # ONLY when the consumer requires nothing. Arithmetic is
                # polymorphic over the numeric spine -- Multiply/Add ask for no
                # particular operand type, so Multiply(Int, Int) is legal and
                # yields Int. `Concat` DOES require Str, and there the coercion
                # is load-bearing: dropping it would hand the backend an Int
                # where it emits a string operation. _required_operand_repr is
                # the authority for that distinction and is already how
                # _insert_str_coercions decides to ADD one; retiring one is the
                # same question asked in the other direction.
                my $required = _required_operand_repr($node->operation, $i);
                my $vacuous  = !defined $required
                    && $repr ne $c->to_repr
                    && Chalk::Grammar::Perl::TypeLibrary::is_subtype($repr, $c->to_repr);

                if ($repr eq $c->to_repr || $vacuous) {
                    $inputs->[$i] = $operand;
                    Chalk::IR::Node->edge_moved;
                    $c->remove_consumer($node) if $c->can('remove_consumer');
                    $operand->remove_consumer($c) if $operand->can('remove_consumer');

                    # A VACUOUS WIDENING'S CONSUMER IS NOW STALE. The producer
                    # computed Multiply's `Num` by joining ITS OPERANDS -- one
                    # of which was the coercion just retired. Dropping the edge
                    # without clearing the stamp leaves the widened answer
                    # standing over narrowed inputs, which is the whole defect
                    # one link further down: `Multiply :Num <- [Int, Int]`.
                    #
                    # Cleared, not recomputed here: `_propagate_computed_reprs`
                    # owns the join rule (`Multiply => 'join'`) and is the one
                    # place that knows it. This pass only invalidates; the
                    # re-propagation below derives the new answer. Restricted to
                    # the vacuous case -- an identity edge ($repr eq to_repr)
                    # changes no type, so its consumer's stamp is still true.
                    # (ONLY ONE THE JOIN RULE DERIVES: a builtin's type -- join's
                    # Str -- is no join of its operands, and cleared it stayed
                    # untyped: fifth final audit, vo05)
                    if ($vacuous && $node isa Chalk::IR::Value && exists $_COMPUTED_REPR{ $node->operation }) {
                        push @stale, $node;
                    }

                    $narrowed++;
                    next;
                }

                my $new = $factory->make('Coerce',
                    inputs    => [$operand],
                    from_repr => $repr,
                    to_repr   => $c->to_repr,
                    wire_from => $c->wire_from // $c->from_repr,
                );
                $new->set_stamp($c->to_repr);

                $inputs->[$i] = $new;
                Chalk::IR::Node->edge_moved;
                # The old Coerce no longer reads the operand.
                $operand->remove_consumer($c) if $operand->can('remove_consumer');
                $narrowed++;
            }
        }
    }

    # RE-DERIVE what the retirements invalidated. Clearing the stamp is safe
    # only because the join rule can recompute it from the operands that
    # remain; a node whose repr cannot be re-derived would be left worse off
    # than before, so this runs the same propagation the loader already
    # trusts rather than inventing an answer here.
    if (@stale) {
        $_->set_stamp(undef) for @stale;
        _propagate_computed_reprs($graphs);
    }

    return $narrowed;
}

sub _ctor_arg_reprs ($graphs) {
    my %map;
    for my $key (sort keys %$graphs) {
        my $g = $graphs->{$key};
        for my $node ($g->nodes->@*) {
            next unless $node->operation eq 'Call'
                && ($node->name // '') eq 'new'
                && $node->can('param_names');
            my $class = $node->class_name // next;
            my $pn    = $node->param_names // next;
            my @args  = $node->inputs->@*;
            for my $i (0 .. $#$pn) {
                my $arg  = $args[$i] or next;
                my $repr = blessed($arg) ? $arg->stamp : undef;
                next unless defined $repr && $_INFERABLE_FIELD_REPR{$repr};

                # JOIN over every construction site, never the first one.
                # `//=` stood here, so the answer depended on the order
                # `sort keys %$graphs` happened to produce. Measured on
                # `Holder->new(v => 42)` and `Holder->new(v => "hello")` in one
                # program: source order alone selected `Str` (correct, the join)
                # or `Int` (WRONG -- a Str is stored into a field stamped Int).
                #
                # This is legitimate BECAUSE chalk is ahead-of-time (perigrin):
                # every construction site is in the program graph, so a join
                # over all of them is true of every value the field can hold.
                # It is the same discipline `_seed_direct_call_arg_reprs`
                # already applies to sub arguments, whose comment records the
                # identical measurement for `g(1); g("hello")`.
                my $k = "$class\0" . $pn->[$i];
                $map{$k} = defined $map{$k} ? _join_repr($map{$k}, $repr) : $repr;
            }
        }
    }
    return %map;
}

# _replay_classes($classes, \%graphs) — rebuild a sealed Chalk::MOP from the
# declarative class section, wiring each method to its loaded graph. Parents are
# declared before children so `superclass =>` can reference the parent's class.
sub _replay_classes ($classes, $graphs) {
    use Chalk::MOP ();

    # Field types are inferred onto the raw records before this point (ctor-arg
    # and ADJUST-store passes in load), so declare_field below sees them.

    my $mop = Chalk::MOP->new;

    for my $name (_classes_in_parent_order($classes)) {
        my $cd     = $classes->{$name};
        my $parent = $cd->{parent};
        my $super  = (defined $parent && length $parent)
            ? $mop->for_class($parent)
            : undef;

        my $cls = $mop->declare_class($name,
            (defined $super  ? (superclass  => $super)  : ()),
            (defined $parent ? (parent_name => $parent) : ()),
            is_class => ( $cd->{is_class} ? true : false ),
        );
        # Recorded so a post-seal pass can tell a DECLARED class from the
        # `main` Chalk::MOP seeds unconditionally.
        $mop->mark_declared($name);
        # ITS SYMBOLS (main's, from B::SoN's package record): what its stash
        # holds; none claimed where the record gives none.
        $cls->declare_symbols( $cd->{symbols}, $cd->{symbols_unknown} // [] )
            if ref $cd->{symbols} eq 'HASH';

        for my $f (($cd->{fields} // [])->@*) {
            my $vname = $f->{name} // '$?';
            my @attrs;
            push @attrs, ':param'  if $f->{is_param};
            push @attrs, ':reader' if $f->{is_reader};
            my $is_reader = $f->{is_reader} ? true : false;

            # A field default (4c-1b) rides as a graph-ref whose Return value is
            # the default Constant; wire it as default_value + has_default. The
            # field type (inferred from the default) becomes the field repr.
            my ($default_node, $has_default);
            if (defined $f->{default_ref}
                && (my $dg = $graphs->{ $f->{default_ref} })) {
                my ($dret) = $dg->returns->@*;
                $default_node = $dret ? $dret->inputs->[0] : undef;
                $has_default  = defined $default_node;
            }

            my $field_type = $f->{type};

            # A field's DECLARED type types its own default expression.
            #
            # The default lives in a separate graph (`Bag::__DEFAULT_0`) that no
            # forward pass can type on its own when the value is an AGGREGATE
            # literal: measured on the pinned producer, the `[10,20,30]` of
            # `field $items = [10,20,30]` arrives `ArrayLiteral :Unknown`, while
            # the identical `[10,20,30]` in an ordinary graph arrives
            # `ArrayLiteral :ArrayRef`. That difference is not a producer bug and
            # %_SEED_REPR must not paper over it: ONE ArrayLiteral op builds both
            # `[1,2,3]` (a reference) and `my @a = (1,2,3)` (a plain array), so
            # the op name does not name the type (see the note at %_SEED_REPR).
            #
            # In a field default the ambiguity is ALREADY RESOLVED, and not by
            # inference -- the field record on the wire carries `type` before
            # either graph is walked. Carrying it down is forward inference from
            # a declaration onto its initializer, which is why it is sound where
            # stamping the CONSTRUCTION SITE is not: that would be typing a value
            # by its consumer.
            #
            # FILL A HOLE, NEVER PREEMPT A SOURCE. Only an unnarrowed default is
            # stamped. A `field $n = 0` default arrives `Constant :Int` -- which
            # is strictly better than that field's own weaker wire type `Scalar`
            # -- and overwriting it would swap an i64 for a %Slot. A type-sound
            # stamp is still a wrong stamp when it was never derived from
            # anything.
            #
            # Without this the default node reaches Target::LLVM with no
            # representation and _require_repr reports it as
            # "Call(new).default.field" (zhi 019f61ad).
            if (defined $field_type
                    && defined $default_node
                    && $default_node isa Chalk::IR::Value
                    && !_is_narrowed($default_node->stamp)) {
                $default_node->set_stamp($field_type);
            }

            # THE DEFAULT AS CODE: its graph, which the class's constructor
            # (K::new) calls on the object being built.
            my $dgraph = defined $f->{default_ref} ? $graphs->{ $f->{default_ref} } : undef;
            $cls->declare_field($vname,
                ($dgraph ? (initializer => Chalk::MOP::Phaser::FieldInit->new(graph => $dgraph,
                    ( defined $f->{default_context} ? ( context => $f->{default_context} ) : () ))) : ()),
                sigil      => substr($vname, 0, 1),
                param_name => $f->{param_name},
                attributes => \@attrs,
                is_reader  => $is_reader,
                (defined $field_type ? (type => $field_type) : ()),
                ($has_default
                    ? (default_value => $default_node, has_default => true)
                    : ()),
                ($f->{default_unmodeled} ? (default_unmodeled => true) : ()),
            );
        }

        my $methods = $cd->{methods} // {};
        # The producer DECLARES each method's return type in the
        # method_return_types sibling map; the loader CARRIES it, exactly as
        # declare_sub below carries a sub's. A wire without the entry
        # predates the declaration and arrives as `Unknown` -- the lattice
        # top -- never as undef. `Unknown` is a real type meaning
        # "inference has not determined this"; undef is an ABSENCE, and an
        # absence forces every downstream consumer to invent its own meaning.
        my $wire_rts = $cd->{method_return_types} // {};

        # THE DECLARED SIGNATURE, from the same metadata channel as the return
        # type. `method_signatures` ships {kind, invocant, mandatory, optional,
        # params:[{index,name,sigil}]} and the loader read it NOWHERE -- it
        # appeared only in test fixtures.
        #
        # The declaration is not recoverable from the graph, which is why this
        # has to be carried rather than derived: the producer emits a Parameter
        # node only for a parameter the body READS, so `method m($k) { 42 }`
        # has none at all and `method m($a,$b) { $b }` has only index 1. An
        # arity scanned out of the graph undercounts both, and the resulting
        # signature disagrees with every call site.
        my $wire_sigs = $cd->{method_signatures} // {};
        for my $mname (sort keys %$methods) {
            # NOT declare_sub's die-on-missing-graph rule, deliberately.
            # An agentic review proposed mirroring it here on symmetry
            # grounds; MEASURED, that regresses a passing test. Real producer
            # wire declares methods whose graph is legitimately absent from
            # the loaded set (SoN::FromOptree::StackSim::merge), and
            # call-target-is-a-metaobject.t asserts the loader keeps going and
            # reports the disagreement at the CALL rather than aborting the
            # whole load. Subs and methods differ here: a sub is recorded only
            # after translate() succeeds, so its absence really is a
            # contradiction; a method's is not.
            my $graph = $graphs->{ $methods->{$mname} };
            # `params` is the DECLARED list, ordered by index and dense --
            # index N is position N, with no holes -- so a consumer can pair
            # parameter N with argument N positionally. A wire predating
            # method_signatures leaves it empty, which is the same "absent"
            # answer the graph-derived arity used to give, so nothing regresses
            # against an old wire; it simply stops improving.
            #
            # ONLY A `declared` SIGNATURE HAS POSITIONAL PARAMETERS. A method
            # written without one (`method get { $n }`) still ships a signature
            # record, as kind=implicit with a SLURPY `@_` standing in the params
            # list -- mandatory 0, optional 0, slurpy '@'. That entry is not a
            # positional parameter and counting it declares arity 1 for a method
            # that takes none, which refuses every call to it.
            #
            # Keyed on `kind` rather than on the params list being non-empty,
            # because the implicit form's list is NOT empty -- it holds the
            # slurpy. Reading the shape instead of the label is what made this
            # look like a working fix on three of four cases.
            my $sig = $wire_sigs->{$mname};
            my @params;
            if ($sig && ($sig->{kind} // '') eq 'declared'
                     && ref($sig->{params}) eq 'ARRAY') {
                # Positionals only: a trailing slurpy (`method m($a, @rest)`)
                # binds no single argument slot, so it is not part of the
                # positional arity the ABI emits.
                my %by_index = map  { $_->{index} => $_ }
                               grep { defined $_->{index}
                                      && ($_->{sigil} // '$') eq '$' }
                               $sig->{params}->@*;
                my $max = (sort { $a <=> $b } keys %by_index)[-1];
                @params = map { $by_index{$_} // { index => $_ } } 0 .. $max
                    if defined $max;
                # A SLURPY ARRAY OR HASH LAST is one formal more -- the
                # arguments past the scalars, which the call passes as an array
                # (`method f(@g)` declared none, and every call refused: pvm
                # 231). Its record keeps the sigil, which is how the ABI knows it.
                my ($sl) = grep { ($_->{sigil} // '') =~ /\A[\@%]\z/ && defined $_->{index} } $sig->{params}->@*;
                push @params, { %$sl, index => scalar @params } if $sl;
            }

            $cls->declare_method($mname,
                # (its body: the loaded graph, else an empty one -- the MOP
                # makes none)
                graph => $graph // Chalk::IR::Graph->new,
                return_type => ($wire_rts->{$mname} // 'Unknown'),
                params      => \@params,
                signature   => $sig,
            );
        }

        # Subs (1b): a `sub` is not a `method` -- it carries no implicit
        # invocant -- so it replays into a MOP::Sub rather than a MOP::Method.
        # The wire distinguishes them at the producer (CvFLAGS & CVf_METHOD).
        #
        # This is the metadata channel that lets consumers STOP recovering
        # sub-level facts by scanning the graph: uses_args in particular cannot
        # be derived reliably, since `@_` has three IR spellings and vanishes
        # entirely for `my ($a,$b) = @_`.
        my $subs = $cd->{subs} // {};
        for my $sname (sort keys %$subs) {
            my $sd  = $subs->{$sname};
            my $key = $sd->{graph} // '';
            # REFUSE a record whose graph is missing rather than declaring a
            # graph-less MOP::Sub. (MOP::Sub's `graph` once defaulted to a fresh
            # EMPTY Chalk::IR::Graph, not undef, so a consumer's `defined`
            # check cannot tell "no body" from "a body" -- it would inline
            # nothing and silently produce a wrong answer. The producer records
            # a sub only after its translate() succeeds, so a missing graph
            # means the wire and the graph set disagree; say so loudly.
            my $graph = $graphs->{$key}
                or die "GAP: class '$name' declares sub '$sname' with graph key "
                     . "'$key', which is not in the loaded graph set.";
            # The producer DECLARES the return type; the loader CARRIES it. A
            # wire without the field predates the declaration and arrives as
            # `Unknown` -- the lattice top -- never as undef. `Unknown` is a
            # real type meaning "inference has not determined this"; undef is
            # an ABSENCE, and an absence forces every downstream consumer to
            # invent its own meaning for it.
            $cls->declare_sub($sname,
                graph       => $graph,
                params      => ($sd->{params} // []),
                uses_args   => ($sd->{uses_args} ? true : false),
                lvalue      => ($sd->{lvalue} ? true : false),
                return_type => ($sd->{return_type} // 'Unknown'),
                ($sd->{signature} ? (signature => $sd->{signature}) : ()),
            );
        }

        # ADJUST blocks (4c-1b): each rides as a graph-ref; replay via
        # declare_adjust with the loaded graph.
        for my $aref (($cd->{adjusts} // [])->@*) {
            my $ag = $graphs->{$aref} or next;
            $cls->declare_adjust(graph => $ag);
        }
        # ITS CONSTRUCTOR (K::new): a sub of @_, the invocant first.
        if ( defined( my $ck = $cd->{constructor} ) ) {
            my $cg = $graphs->{$ck}
                or die "GAP: class '$name' names constructor '$ck', which is not in the loaded graph set.";
            $cls->declare_constructor( Chalk::MOP::Sub->new(name => 'new', class => $cls, graph => $cg,
                params => ['@_'], uses_args => true) );
        }
        # ITS FIELD SETUP (K::__INITFIELDS): a sub of @_, the object first.
        if ( defined( my $ik = $cd->{init_fields} ) ) {
            my $ig = $graphs->{$ik}
                or die "GAP: class '$name' names field setup '$ik', which is not in the loaded graph set.";
            $cls->declare_field_setup( Chalk::MOP::Sub->new(name => '__INITFIELDS', class => $cls, graph => $ig,
                params => ['@_'], uses_args => true) );
        }
        # A followed module's subs the program never reaches: names only.
        $cls->declare_unloaded($_) for sort +($cd->{unloaded} // [])->@*;
        # Its overloading by method name (audit 8 R25).
        $cls->declare_overload( $_, $cd->{overloads}{$_} ) for sort keys +( $cd->{overloads} // {} )->%*;
        $cls->declare_overload_fallback if $cd->{overload_fallback};
    }

    $mop->seal;

    # FieldAccess reprs are stamped by load's pre-seal pass (before
    # _replay_classes is called), and _mop->seal / class replay does not create
    # new FieldAccess nodes or re-type fields, so a tail re-stamp here is
    # redundant (idempotent) -- removed in the 019f4625 cleanup pass. The
    # universal repr pass (_seed_and_propagate_reprs) and method-Call stamping
    # run afterward in load as before.

    return $mop;
}

# _join_repr(@reprs) -> the least upper bound of the arms on the type lattice.
#
# A left fold of TypeLibrary::join_types, which is the lattice authority. This
# routine holds no widening order of its own: it was first `%_REPR_RANK = (Int
# => 0, Num => 1, Str => 2)` (the Int <: Num <: Str chain re-encoded as
# integers) and then a scan for an arm that is a supertype of all the others.
# Both were a second copy of something TypeLibrary already states, and both
# were PARTIAL -- they could only answer with a type an arm already named, so a
# pair whose LUB is neither arm came back undef. `Undef` and `Int` are siblings
# under `Scalar`: the lattice joins them at Scalar, the arm-scan said undef, and
# downstream read that as "inference failed" when it was the join that could not
# express the answer.
#
# The fold is TOTAL: every pair of lattice elements has a join, bottoming out at
# `Unknown` for elements sharing no ancestor (Slot with anything else). Note
# what that means for the callers -- `Unknown` is now a RESULT, not just an
# input, and it ABSORBS (join_types:309), so an arm inference could not type
# makes the whole merge Unknown rather than being discarded in favour of the
# known arm. That is deliberate (spec section 10): typing a merge from one arm
# when the other is unknown is a guess about the unknown one.
#
# Returns undef ONLY for the empty arm list. No arms is not a join with an
# answer; every other input has one.
sub _join_repr (@reprs) {
    return undef unless @reprs;

    my $acc = shift @reprs;
    $acc = Chalk::Grammar::Perl::TypeLibrary::join_types($acc, $_) for @reprs;
    return $acc;
}

# _seed_and_propagate_reprs(\%graphs) — the universal repr pass (runs for EVERY
# graph, class or not). Seeds aggregate/regex node reprs, then fixpoint-
# propagates through computed nodes and aggregate reads (Subscript) until no
# more reprs can be derived.
sub _seed_and_propagate_reprs ($graphs) {
    for my $g (values %$graphs) {
        # Seed over $g->nodes PLUS the control-chain closure. A loop CONDITION
        # (a comparison with control_in=Loop) and its input closure -- e.g. the
        # `Length(@a)` bound of a foreach-over-array (`for my $x (@a)`) and the
        # array ArrayRef -- are reachable only via the Loop's consumers, not the
        # Return value chain, so $g->nodes alone omits them. Without a seed the
        # ArrayRef/Length never get a repr and hit the backend NO-REPR guard when
        # the loop-condition is lowered (only visible when the body does not also
        # read an element, which would pull the array into the value chain).
        my %seen;
        my @seed_nodes;
        for my $n ($g->nodes->@*, _control_chain_nodes($g)) {
            next unless blessed($n);
            push @seed_nodes, $n unless $seen{ $n->id }++;
        }
        for my $node (@seed_nodes) {
            next if _is_narrowed($node->stamp);
            # A qr// compiled-regex literal is a Constant of const_type 'regex';
            # its repr is Regex (the matcher value the backend resolves
            # statically). Keyed on const_type, not node kind, so it can't live
            # in the op-keyed seed table.
            if ($node->operation eq 'Constant'
                && $node->can('const_type')
                && ($node->const_type // '') eq 'regex') {
                $node->set_stamp('Regex');
                next;
            }
            # A LITERAL NO STAMP CAME WITH (a graph built by hand, not off the
            # wire) is typed by what it is: T1 stamps every node (94316971).
            # Absent only: a wire's Unknown is an answer, kept as sent.
            if ($node->operation eq 'Constant' && _stamp_is_absent($node)
                && $node->can('const_type')
                && defined( my $t = $_CONST_TYPE_REPR{ $node->const_type // '' } )) {
                $node->set_stamp($t);
                next;
            }
            my $seed = $_SEED_REPR{ $node->operation } // next;
            $node->set_stamp($seed);
        }
    }
    _propagate_computed_reprs($graphs);
    return;
}

# _control_chain_nodes($graph) — the statement-effect nodes reachable ONLY via
# control_in (an element-store Assign / void Call demoted to control_in), PLUS
# their transitive input closure. $g->nodes walks inputs from the returns' value
# only, so a store's value subtree (e.g. `$a[0] = $b[0]`, where $b[0] is reached
# only through the store) is otherwise unseen and stays untyped. Follows
# control_in from every returns() node, then closes over inputs of each.
#
# A loop-body / branch-body store whose RESULT is never read (no value edge and
# no post-body read observes its memory) is reachable only through the body's
# control node (a Proj). The Return's control_in chain reaches the Loop/If via
# the exit Region's inputs, but the BODY Proj hangs off the Loop/If as a
# consumer, and the store hangs off that body Proj as a consumer. So this walk
# also follows consumers that are Projs (the CFG body entry) or statement effects
# (nodes carrying a control_in — the stores themselves). The consumer step is
# scoped to those two kinds — arbitrary value fan-out is not pulled in — so it
# discovers control-only-reachable stores without over-collecting (019f3559).
sub _control_chain_nodes ($graph) {
    my %seen;
    my @out;
    # Seed: the control_in predecessor of each return + effect in the chain,
    # PLUS any trailing void statement-effect Calls carried as extra Return
    # inputs. A void method call (`$c->inc;`) is not the return value, so the
    # loader keeps it as inputs[1..] rather than demoting it to control_in; its
    # own control_in chain threads the preceding void effects. Seeding from it
    # here lets those effects be discovered and repr-stamped (else the backend
    # NO-REPR guard fires on a non-tail void Call).
    my @q;
    for my $r (grep { blessed($_) } $graph->returns->@*) {
        my $c = $r->can('control_in') ? $r->control_in : undef;
        push @q, $c if defined $c && blessed($c);
        if ($r->can('inputs') && defined $r->inputs) {
            my @ins = $r->inputs->@*;
            push @q, grep {
                blessed($_) && $_->can('control_in') && defined $_->control_in
            } @ins[ 1 .. $#ins ];
        }
    }
    while (my $n = shift @q) {
        next unless blessed($n);
        next if $seen{ $n->id }++;
        push @out, $n;
        # Follow control_in (chained effects) AND inputs (the effect's operands).
        my $c = $n->can('control_in') ? $n->control_in : undef;
        push @q, $c if defined $c && blessed($c);
        push @q, grep { blessed($_) } $n->inputs->@*
            if $n->can('inputs') && defined $n->inputs;
        # Follow consumers that are body Projs (the CFG entry into a loop/branch
        # body) or statement effects (nodes carrying a control_in — the stores
        # themselves): a body-nested store hangs off its body Proj as a consumer,
        # and that Proj hangs off the Loop/If as a consumer, so consumers are the
        # only edges that reach it.
        if ($n->can('consumers') && defined $n->consumers) {
            push @q, grep {
                blessed($_)
                    && ($_->operation eq 'Proj'
                        || ($_->can('control_in') && defined $_->control_in))
            } $n->consumers->@*;
        }
    }
    return @out;
}

sub _propagate_computed_reprs ($graphs) {
    for my $g (values %$graphs) {
        # $g->nodes walks inputs only; a threaded statement-effect node (an
        # element-store Assign / void Call) reached only via control_in is not in
        # it. Augment with the control-chain nodes so their reprs get inferred
        # too -- else a store of a value whose repr this pass derives (e.g. a
        # Subscript) leaves the Assign untyped and it hits the backend NO-REPR
        # guard.
        my %seen;
        my @nodes;
        for my $n ($g->nodes->@*, _control_chain_nodes($g)) {
            next unless blessed($n);
            push @nodes, $n unless $seen{ $n->id }++;
        }
        my $changed = 1;
        while ($changed) {
            $changed = 0;
            for my $node (@nodes) {
                # A JOIN-OP STAMP CAN GO STALE UNDER ITS OWN OPERANDS. The
                # bailout below is what keeps this fixpoint terminating, but a
                # `join` node (Add/Multiply/And/...) computed its answer FROM
                # its inputs, and a later pass can narrow those inputs -- two
                # `Call :Num` operands becoming `Call :Int` once their callee
                # settled. The Add then holds a Num nothing supports any more,
                # and the corpus specs for F14/F15 pin the Int.
                #
                # RE-DERIVED ONLY DOWNWARD, and only when every operand is
                # narrowed: the recomputed join must be a strict SUBTYPE of the
                # stamp it replaces. That preserves termination (a stamp
                # descends a finite lattice finitely often) and keeps this
                # forward inference -- the node is retyped from its own inputs,
                # never from a consumer's requirement.
                if (_is_narrowed($node->stamp)
                    && _computed_repr($node) eq 'join') {
                    my $inputs = $node->can('inputs') ? $node->inputs : undef;
                    my @operand_reprs =
                        map  { $_->stamp }
                        grep { $_ isa Chalk::IR::Value
                                 && _is_narrowed($_->stamp) }
                        ($inputs ? $inputs->@* : ());
                    my $have = $node->stamp;
                    if ($inputs && @operand_reprs == scalar(grep { blessed($_) } $inputs->@*)
                        && @operand_reprs) {
                        my $want = _join_repr(@operand_reprs);
                        if (defined $want && $want ne $have
                            && Chalk::Grammar::Perl::TypeLibrary::is_subtype($want, $have)) {
                            $node->set_stamp($want);
                            $changed = 1;
                        }
                    }
                }

                next if _is_narrowed($node->stamp);
                my $op = $node->operation;

                # A Subscript reads an element out of an aggregate container:
                # its repr is the element type, inferred from the container's
                # element reprs (an ArrayRef/HashRef of Ints yields an Int).
                # BUT a statically-provable MISS (an out-of-bounds literal array
                # index, or a hash key absent from a literal HashRef) reads
                # perl's undef, not an element -- it must load as Slot (the
                # tagged {defined=false} path the backend prints as Undef:), NOT
                # the element type (which the backend prints as the payload 0, a
                # silent miscompile). Only fires over a SCALAR-literal aggregate
                # (a Constant index/key and a container whose inputs are all
                # plain scalars -- no nested list-flattening aggregate); a
                # dynamic index/key or a flattened container stays the element
                # repr (019f2e25).
                if ($op eq 'Subscript') {
                    # THE LITERAL SPEAKS FOR AN UNWRITTEN ARRAY ONLY. A read at
                    # a later memory version -- after a push, a store -- reads
                    # what was written since: `my @a = (10); push @a, 4, 5;
                    # $a[2]` was "statically" undef, and printed "" for 5.
                    # B::SoN draws the same line (memory still at MemStart).
                    #
                    # Only the MISS is the literal's alone to decide. Its
                    # element TYPE joins every element store's, so it still
                    # holds once memory has moved -- unless a call was handed
                    # the container (push, or a sub through @_), whose values
                    # no store records. Dropped too, a hash read after a store
                    # in an arm had no type, and printed nothing for 3.
                    my $mem = $node->mem_in;
                    my $written = blessed($mem) && $mem->operation ne 'MemStart';
                    next if $written && _handed_to_a_call( $node->inputs->[0] );
                    if (!$written && _static_miss( $node->inputs->[0], $node->inputs->[1] )) {
                        # `Undef`, not `Slot` (perigrin, 2026-08-27/29). A read
                        # that is not there has a TYPE -- undef -- and `Undef`
                        # is a lattice member. `Slot` is its ENCODING and is not
                        # in the lattice at all, so writing it here overwrote
                        # the type axis with an encoding: the one destructive
                        # use of the `representation` alias, and the reason
                        # nothing in lib/ could safely read ->stamp.
                        #
                        # The producer already agrees: an out-of-range literal
                        # index and an absent literal hash key both arrive
                        # stamped `Undef` (verified on the wire, producer
                        # 9d23bda). So this now REINFORCES the wire's answer
                        # rather than replacing it.
                        $node->set_stamp('Undef');
                        $changed = 1;
                        next;
                    }
                    my $repr = _element_repr( $node->inputs->[0] );
                    next unless defined $repr;
                    my $prev = $node->stamp;
                    next if defined $prev && $prev eq $repr;
                    $node->set_stamp($repr);
                    $changed = 1;
                    next;
                }

                # An Assign's result IS the stored value, so its repr is the
                # value input's (inputs[-1], the rhs; a stmt-effect store's
                # leading control was already split off by the loader). Run in
                # the fixpoint so the value's own repr (e.g. a Subscript inferred
                # this same pass) is available before the Assign is stamped.
                if ($op eq 'Assign') {
                    my $value = $node->inputs->[-1];
                    next unless defined $value && blessed($value);
                    my $repr = $value->stamp // next;
                    my $prev = $node->stamp;
                    next if defined $prev && $prev eq $repr;
                    $node->set_stamp($repr);
                    $changed = 1;
                    next;
                }

                # BLESS RETURNS ITS REFERENCE: the same pointer, whose class
                # only ref() and dispatch can see (the backend's bless table).
                if ($op eq 'Call' && ( $node->dispatch_kind // '' ) eq 'builtin'
                        && ( $node->name // '' ) eq 'bless') {
                    my $r  = $node->inputs->[0];
                    my $st = blessed($r) ? $r->stamp // '' : '';
                    if ($st =~ /\A(?:Array|Hash|Scalar)Ref\z/ && ( $node->stamp // '' ) ne $st) {
                        $node->set_stamp($st);
                        $changed = 1;
                    }
                    next;
                }

                # LENGTH IS Maybe[Int], AN Int OF AN OPERAND THAT CANNOT BE UNDEF
                # (TypeLibrary::length_result): re-asked as the operand narrows.
                if ($op eq 'Length') {
                    my $in   = $node->inputs->[0];
                    my $want = Chalk::Grammar::Perl::TypeLibrary::length_result( blessed($in) ? $in->stamp : undef );
                    next if ( $node->stamp // '' ) eq $want;
                    $node->set_stamp($want);
                    $changed = 1;
                    next;
                }

                my $rule = _computed_repr($node) || next;
                if ($rule ne 'join') {
                    my $prev = $node->stamp;
                    next if defined $prev && $prev eq $rule;
                    $node->set_stamp($rule);
                    $changed = 1;
                    next;
                }
                my @in = grep { defined && blessed($_) } $node->inputs->@*;

                # A TernaryExpr's inputs are (cond, then, else), but `$c ? $a :
                # $b` NEVER evaluates to `$c` -- the condition is not a value
                # the expression can yield, so it must not enter the join.
                # Including it poisons the result: a Boolean condition is off the
                # Int<:Num<:Str chain, so no candidate dominates and the node
                # goes untyped even when both arms agree.
                #
                # The PRODUCER already joins arms-only (FromOptree.pm:4145,
                # Stamp::join($true_val->stamp, $false_val->stamp)); this side
                # disagreed with it. Order is documented there: inputs[1]=true,
                # inputs[2]=false.
                #
                # TernaryExpr ONLY. Phi's inputs are its arms, and DefinedOr is
                # a BinOp whose two operands are both results -- neither has a
                # condition among its inputs to drop.
                @in = @in[ 1 .. $#in ] if $op eq 'TernaryExpr' && @in > 1;

                # A PHI IN A CYCLE (a loop phi and the merge inside its body)
                # waits on itself: each is Unknown until the other is typed.
                # Start the cycle from its typed operands -- an Unknown phi
                # operand will be what this one is.
                @in = grep { !( $_->operation eq 'Phi' && ( $_->stamp // 'Unknown' ) eq 'Unknown' ) } @in
                    if $op eq 'Phi' && grep { !( $_->operation eq 'Phi' && ( $_->stamp // 'Unknown' ) eq 'Unknown' ) } @in;
                my @reprs = map { $_->stamp } @in;
                next if grep { !defined } @reprs;          # an input still untyped

                # A `Slot` arm is NOT dropped here, and the reason is worth
                # stating because dropping it looks reasonable.
                #
                # `Slot` is Maybe[word] with the word's type nowhere in the
                # node, so it cannot be ranked -- _join_repr has no chain to
                # place it on and the whole merge goes untyped. The tempting fix
                # is to drop the Slot arm and type the merge from the other one,
                # since `//` decides the maybe-ness anyway.
                #
                # That is WRONG, and measurably: it tells the backend to unbox
                # the Slot's payload as the other arm's type, on a claim nothing
                # established. For a Str-element array it emits
                # `phi %Str [ i64 ... ]`; where both encodings are i64 it would
                # not even fail loudly.
                #
                # A merge of "maybe" and "definitely" is resolved by PROVING one
                # arm dead (Chalk::Bootstrap::Optimizer::DefinedOrFold, which
                # deletes the merge outright when the index is statically
                # decidable) or by BOXING to the common encoding. Never by
                # unboxing on an unproven type. An untyped merge that reaches
                # the backend is a GAP, which is the correct outcome until the
                # boxing path exists.

                # KILDALL'S STORE DISCIPLINE (1973, step A4). The join folds the
                # node's EXISTING stamp in as an operand, so each successive store
                # is >= the last and the sequence is an ascending chain in a
                # lattice of height ~6. Joining inputs ALONE lets a store move
                # SIDEWAYS between incomparable elements, which the change guard
                # below cannot stop -- termination would then be luck of which
                # moves happen to be reachable rather than a proof.
                my $widest = _join_repr($node->stamp, @reprs);
                # ARMS WITH NO JOIN THAT ARE ALL SCALARS -- a number and undef
                # -- box to a Scalar: each arm a Slot, nothing unboxed on an
                # unproven type (the safe direction the note above asks for).
                # So does a phi or a `//` -- each yields one of its operands --
                # and a reference arm is a scalar too: its Slot keeps its tag
                # (pvm 070: `defined $v ? $v : []`; a loop phi over a target a
                # list assignment stored).
                #
                # NOT every Scalar arm: an inlined sub's merge over `shift` is
                # resolved per call site by the backend, from the caller's
                # values -- boxed here it lost that (an Int return read as a
                # list element of Unknown). Only an arm that is a reference, a
                # list assignment's target, or a merge this rule boxed.
                my $boxable = $op eq 'TernaryExpr' || grep {
                    ( $_->stamp // '' ) =~ /\A(?:ArrayRef|HashRef|CodeRef|ScalarRef)\z/
                    || ( $_->operation eq 'LexicalAccess' && ( $_->stamp // '' ) eq 'Scalar'
                         && !defined $_->inputs->[0] && !blessed( $_->mem_in ) )
                    || ( $_->operation eq 'Phi' && ( $_->stamp // '' ) eq 'Scalar' )
                } @in;
                $widest = 'Scalar'
                    if $boxable && $op =~ /\A(?:TernaryExpr|Phi|DefinedOr)\z/ && ( $widest // 'Unknown' ) eq 'Unknown'
                    && !( grep { !/\A(?:Int|Num|Str|Boolean|Undef|Scalar|ArrayRef|HashRef|CodeRef|ScalarRef)\z/ } @reprs )
                    && ( $op eq 'TernaryExpr' || grep { /\A(?:Scalar|Undef|ArrayRef|HashRef|CodeRef|ScalarRef)\z/ } @reprs )
                    && ( $node->stamp // 'Unknown' ) =~ /\A(?:Unknown|Int|Num|Str|Boolean|Undef|Scalar)\z/;
                next unless defined $widest;
                my $prev = $node->stamp;
                    next if defined $prev && $prev eq $widest;
                    $node->set_stamp($widest);
                $changed = 1;
            }
        }
    }
    return;
}

# _unwrap_ref($container) — a Ref container (`$r->[0]` where $r=\@a) aliases its
# target aggregate, so element-repr / static-miss inference must read the wrapped
# ArrayRef/HashRef, not the Ref (which carries no aggregate structure of its own).
# No-op for every non-Ref container. Mirrors Target::LLVM::_unwrap_ref_container.
sub _unwrap_ref ($container) {
    return $container unless defined $container && blessed($container)
        && $container->operation eq 'Ref';
    return $container->inputs->[0];
}

# _resolve_aggregate($node) — follow a chain of Subscript reads over LITERAL
# aggregates at CONSTANT indices back to the concrete aggregate node being read,
# so a nested deref ($r->[1][0]) can be typed statically. `Subscript(ArrayRef
# literal, const idx)` resolves to the ArrayRef's idx-th input; a HashRef needs a
# literal-key scan (not modelled -- returns the node unchanged, an honest fall
# through to undef). Returns the node unchanged when it is not a resolvable
# Subscript. Cycle-guarded via a bounded depth (aggregate nesting is shallow).
sub _resolve_aggregate ($node) {
    my $depth = 0;
    while (blessed($node) && $node->operation eq 'Subscript' && $depth++ < 64) {
        my $c   = _unwrap_ref($node->inputs->[0]);
        my $idx = $node->inputs->[1];
        last unless blessed($c) && $c->operation eq 'ArrayLiteral'
            && blessed($idx) && $idx->operation eq 'Constant'
            && ($idx->const_type // '') eq 'integer';
        my $i   = $idx->value;
        my @els = $c->inputs->@*;
        # Only a provable in-bounds literal index resolves; anything else stays a
        # Subscript (falls through to undef -- an honest GAP, not a guess).
        last if $i < 0 || $i > $#els;
        $node = _unwrap_ref($els[$i]);
    }
    return $node;
}

# _element_repr($container) — the element type of an ArrayRef/HashRef container,
# inferred as the widest element repr of its inputs JOINED WITH the repr of
# every value STORED into it. For a HashRef the inputs alternate key,value; the
# values are the odd positions. Returns undef when the element types are not yet
# known.
#
# The stores matter because a container is not frozen at its initializer: in
# `my @a=(1,2); $a[0]="hello";` the literals say Int and the live element is a
# Str. Reading the initializers alone stamps every later read Int, and a Str
# then reaches the backend wearing an Int stamp.
sub _element_repr ($container) {
    $container = _resolve_aggregate(_unwrap_ref($container));
    return undef unless defined $container && blessed($container);
    my $op = $container->operation;
    my @in = $container->inputs->@*;
    my @elems;
    if ($op eq 'ArrayLiteral') {
        @elems = @in;
    }
    elsif ($op eq 'HashLiteral') {
        @elems = @in[ grep { $_ % 2 } 0 .. $#in ];   # odd = values
    }
    else {
        return undef;   # container repr not a literal aggregate we can read
    }
    my @reprs = map { blessed($_) ? $_->stamp : undef } @elems;
    # An UNTYPED store contributes undef, which fails the all-defined check
    # below — correct, because the caller runs inside the repr fixpoint and
    # will ask again once that store's rhs is typed. Answering from the
    # literals alone while a store is still untyped would commit to a type the
    # store may be about to widen.
    push @reprs, map { blessed($_) ? $_->stamp : undef }
                 _element_store_values($container);
    return undef unless @reprs;
    return undef if grep { !defined } @reprs;
    # A FLATTENED element (an Array or a List in the literal) is several
    # elements, each a scalar of its own: read by its slot's tag. Taken as the
    # element type, `$k[1]` of `(sort(keys %h), "z")` read as a List.
    # A CALL'S Array (sort, keys, a sub's list) flattens too. Every element an
    # Array that is not a call is chalk's own nested array, kept as it was.
    # SO DOES A MERGE'S: `$e ? @{ $r->{s} // [] } : ()` is a Phi of an array
    # and a list, which flattens -- read as a nested array, its element was
    # an Array and lli rejected the module (pvm 211).
    # SO DOES A NAMED ARRAY: `map { $_ + 1 } @r` walks (@r), each element read
    # by its tag; read as a nested array, lli rejected the module.
    # SO DOES `@a && LIST`: either side's list, flattened (pvm 089).
    # SO DOES A DEREF: `my @c = @$r` (Test::Chalk::_isa_ok2's `@classes`, whose
    # element a foreach iterator in memory reads since aliases-as-places).
    # SO DOES @_: `my @c = @_` made where a store may change it (audit 8)
    return 'Scalar' if grep { /\A(?:List|Hash)\z/ } @reprs
        or grep { blessed($_) && $_->operation =~ /\A(?:Call|Phi|TernaryExpr|LexicalAccess|PostfixDeref|And|Or|ArgsSource)\z/ && ( $_->stamp // '' ) eq 'Array' } @elems
        or ( grep { $_ eq 'Array' } @reprs ) && grep { $_ ne 'Array' } @reprs;
    # A NESTED aggregate: the elements are themselves aggregates ([[1,2],[3,4]]).
    # Aggregate reprs (ArrayRef/HashRef) are not scalar-widenable, so the element
    # type is that repr only when every element shares it homogeneously; a mixed
    # aggregate/scalar or ArrayRef/HashRef element set has no single element type
    # (references R8). Scalar elements fall through to the widening below.
    my %uniq = map { $_ => 1 } @reprs;
    if (keys %uniq == 1 && ($reprs[0] eq 'ArrayRef' || $reprs[0] eq 'HashRef')) {
        return $reprs[0];
    }
    # AN ELEMENT IS A SCALAR (perigrin: `$a[0]`, `$h{k}` start with `$`):
    # elements nothing typed join to Unknown, the lattice top, but the read
    # is bounded -- at least Scalar (pvm 143).
    my $j = _join_repr(@reprs);
    return $j eq 'Unknown' ? 'Scalar' : $j;
}

# THE ELEMENT-STORE WALK, shared by the two functions below.
#
# A store's lvalue is a Subscript over the container, so every store is
# reachable from the container by CONSUMER EDGES alone — container -> its
# Subscript consumers -> each Subscript's Assign consumer -> that Assign. No
# memory model, no statement ordering, no whole-program table. A post-store
# READ is a Subscript consumer of the container too, but it is never an
# Assign's inputs[0], which is exactly what distinguishes it from an lvalue.
#
# Returns the Assign nodes, in deterministic (node id) order.
sub _element_stores ($container) {
    $container = _resolve_aggregate(_unwrap_ref($container));
    return () unless defined $container && blessed($container)
        && $container->can('consumers');
    my @stores;
    for my $sub ($container->consumers->@*) {
        next unless blessed($sub) && $sub->operation eq 'Subscript';
        for my $use ($sub->can('consumers') ? $sub->consumers->@* : ()) {
            next unless blessed($use) && $use->operation eq 'Assign';
            my @ai = ($use->inputs // [])->@*;
            next unless @ai >= 2;
            next unless blessed($ai[0]) && $ai[0] == $sub;   # lvalue, not rhs
            push @stores, $use;
        }
    }
    my %seen;
    return grep { !$seen{ $_->id }++ }
           sort { ($a->id // '') cmp ($b->id // '') } @stores;
}

# _has_element_store($container) — true iff anything is ever stored into this
# container's elements. A consumer asking "is this container still the literal I
# can see?" must answer no from the FIRST store, whether or not that store's
# value can be read: an untyped store still changes what lives there.
sub _has_element_store ($container) {
    return scalar(_element_stores($container)) ? true : false;
}

# _element_store_values($container) — the value each store writes (an Assign's
# rhs is its last input), in the same order.
sub _element_store_values ($container) {
    return map { ($_->inputs // [])->[-1] } _element_stores($container);
}

# _static_miss($container, $index) — true iff a Subscript read is a provable
# MISS at load time: an out-of-bounds integer index into a literal ArrayRef, or
# a string key absent from a literal HashRef. Only literal-over-literal accesses
# are decidable here; a dynamic container or index returns false (the read keeps
# the element repr and is bounds-checked at runtime). A miss reads perl's undef,
# so the Subscript must load as Slot, not the element type.
# _handed_to_a_call($container) -> true when a Call takes the container (or
# a reference to it) as an argument: it may write elements no Subscript
# store records (push, unshift, splice; a sub writing through @_).
sub _handed_to_a_call ($container) {
    $container = _resolve_aggregate(_unwrap_ref($container));
    return false unless defined $container && blessed($container);
    for my $c (($container->consumers // [])->@*) {
        next unless blessed($c);
        return true if $c->operation eq 'Call';
        return true if $c->operation eq 'Ref'
            && grep { blessed($_) && $_->operation eq 'Call' } ($c->consumers // [])->@*;
    }
    return false;
}

sub _static_miss ($container, $index) {
    # Resolve a nested container the SAME way _element_repr does: a Subscript over
    # a literal aggregate at a constant index resolves to the inner literal, so an
    # OOB inner index ($r->[1][5]) is a provable miss. This MUST mirror
    # _element_repr's resolution -- if the two disagree, an OOB nested read gets
    # the element type (Int) instead of a Slot and silently reads 0 instead of
    # undef (a miscompile; found by the R8 nested-deref adversarial review).
    $container = _resolve_aggregate(_unwrap_ref($container));
    return false unless defined $container && blessed($container);
    return false unless defined $index && blessed($index)
        && $index->operation eq 'Constant';
    my $op = $container->operation;

    # A nested aggregate input is Perl list-flattening ((@x, 99) / (%base, ...)):
    # it occupies ONE input slot but expands to many elements at runtime, so a
    # static length or key-scan over inputs is wrong. Bail to element-repr (a
    # HIT) -- deciding a miss here would turn a valid read into a false Slot
    # (undef). Only a scalar-literal aggregate (all inputs plain scalars) is
    # statically decidable.
    #
    # THE TEST IS ARITY, NOT OP NAME. This listed ArrayLiteral and HashLiteral
    # because those were the flattening shapes that had been met; a Slice
    # flattens exactly the same way and was not named, so `my @t = @a[-2,-1];
    # $t[1]` counted the container's inputs as ONE, read index 1 as past the
    # end, and stamped `Undef` -- for a read perl answers 4. A stamp of Undef
    # is not a missing type, it is a WRONG one: the backend emits the tagged
    # undef path and the program prints nothing where perl prints a value.
    #
    # So the question is "can this input stand for more than one element", and
    # a node's STAMP already answers it. List/Array/Hash are the plural types;
    # anything stamped one of them occupies one slot and expands to an unknown
    # number, which is the same reason a nested literal does. Keyed on the type
    # rather than on a list of ops, so ExpressionList/ListAppend/ListAssign --
    # which are equally plural and equally unnamed here -- are covered without
    # this list having to grow again.
    #
    # Found via perl5-son's own instance of this bug (b53a881); chalk
    # reproduces it independently, and still did with their fix in place,
    # because this guard is chalk's, over chalk's own loaded graph.
    my $flattens = grep {
        blessed($_) && do {
            my $op = $_->operation;
            my $r  = $_ isa Chalk::IR::Node ? ($_->stamp // '') : '';
            $op eq 'ArrayLiteral' || $op eq 'HashLiteral'
                || $r eq 'List' || $r eq 'Array' || $r eq 'Hash'
                || $r eq 'Unknown'   # an untyped call (unpack) may return many
                || ($op eq 'Slice' || $op eq 'ExpressionList'
                    || $op eq 'ListAppend' || $op eq 'ListAssign');
        }
    } $container->inputs->@*;
    return false if $flattens;

    if ($op eq 'ArrayLiteral') {
        # An integer literal index; out of bounds (or negative past the start)
        # is a miss. A negative index within range (perl's from-the-end) is NOT
        # a miss, so only flag idx >= len or idx < -len.
        return false unless ($index->const_type // '') eq 'integer';
        my $idx = $index->value;
        my $len = scalar $container->inputs->@*;
        return ($idx >= $len || $idx < -$len) ? true : false;
    }
    if ($op eq 'HashLiteral') {
        # A string key absent from the literal keys (even positions) is a miss.
        my $key = $index->value // return false;
        my @in  = $container->inputs->@*;
        for my $i (grep { $_ % 2 == 0 } 0 .. $#in) {   # even = keys
            my $k = $in[$i];
            next unless blessed($k) && $k->operation eq 'Constant';
            return false if ($k->value // '') eq $key;   # present -> not a miss
        }
        return true;   # exhausted the literal keys with no match
    }
    return false;   # container not a literal aggregate we can decide
}

# _infer_param_field_types($classes, \%graphs) — type a :param field with no
# declared type from the CONSTRUCTOR ARGUMENT: a Call(new) binds param_names[i]
# -> inputs[i], so a field whose param_name matches carries the argument's repr.
# Fills the raw field record so declare_field (the MOP / struct layout) and
# _stamp_field_access_reprs (the FieldAccess nodes) both see it. Cross-graph: the
# Call(new) is in the driver graph, the field in a class section. Returns the
# number of field types newly inferred.
# _may_start_undef($field, \%graphs) -> true when a new object's field may be
# undef: its default is undef, or it has neither a default nor a :param. Such
# a field stays Scalar: a read narrowed to the argument's or a store's repr
# would not see the undef.
sub _may_start_undef ($f, $graphs) {
    return !$f->{is_param} if !defined $f->{default_ref};
    my $dg = $graphs->{ $f->{default_ref} };
    my ($dret) = $dg ? $dg->returns->@* : ();
    my $d = $dret ? $dret->inputs->[0] : undef;
    return blessed($d) && ($d->stamp // '') eq 'Undef';
}

sub _infer_param_field_types ($classes, $graphs) {
    my %ctor_arg_repr = _ctor_arg_reprs($graphs);
    my $inferred = 0;
    for my $cname (keys %$classes) {
        for my $f (($classes->{$cname}{fields} // [])->@*) {
            # NOT `defined`: the producer sends `Scalar` for an untyped
            # :param field -- the honest un-narrowed top -- and Scalar is
            # defined. Guarding on definedness stopped this inference the day
            # the producer started being explicit, leaving every :reader return
            # Scalar and reaching the backend as Coerce[Scalar -> Num], which
            # has no arm. _is_narrowed already states the rule.
            next if _is_narrowed($f->{type});
            my $pn = $f->{param_name} // next;
            my $repr = $ctor_arg_repr{"$cname\0$pn"} // next;
            next if _may_start_undef($f, $graphs);
            $f->{type} = $repr;
            $inferred++;
        }
    }
    return $inferred;
}

# _infer_field_types_from_stores($classes, \%graphs) — type a field with no
# declared type from the value an ADJUST block stores into it. An ADJUST store
# is Assign(control, FieldAccess(ix)-lvalue, value); when the value carries a
# repr, that repr is the field's type. Writes the type onto the raw field record
# (so _stamp_field_access_reprs and the MOP both see it) only when the field is
# still untyped — never overrides a declared or constructor-argument type.
# Returns the number of field types newly inferred.
sub _infer_field_types_from_stores ($classes, $graphs) {
    # (class, fieldix) -> stored value repr, from Assign(FieldAccess-lvalue, val).
    # A stmt-effect field store is threaded via control_in (not a data input of
    # the Return), so it is reachable only by following control_in as well as
    # data inputs -- Graph::nodes walks data edges, so collect the store nodes by
    # a BFS over both edge kinds from each Return.
    my %store_repr;
    for my $g (values %$graphs) {
        my %seen;
        my @queue = grep { blessed($_) } $g->returns->@*;
        while (my $node = shift @queue) {
            next if $seen{ $node->id }++;
            push @queue, grep { blessed($_) } $node->inputs->@*;
            push @queue, $node->control_in
                if $node->can('control_in') && blessed($node->control_in);

            next unless $node->operation eq 'Assign';
            # A loaded stmt-effect Assign carries control in control_in, so its
            # data inputs are [target, value].
            my ($lv, $val) = ($node->inputs->[0], $node->inputs->[1]);
            next unless blessed($lv) && $lv->operation eq 'FieldAccess';
            next unless blessed($val);
            my $repr = $val->stamp // next;
            my $key  = ($lv->field_stash // '') . "\0" . ($lv->field_index // -1);
            # A field written with conflicting reprs across stores is ambiguous;
            # leave it untyped (a GAP) rather than pick one (a possible miscompile).
            $store_repr{$key} = exists $store_repr{$key}
                && ($store_repr{$key} // '') ne $repr ? undef : $repr;
        }
    }

    my $inferred = 0;
    for my $cname (keys %$classes) {
        for my $f (($classes->{$cname}{fields} // [])->@*) {
            # NOT `defined`: the producer sends `Scalar` for an untyped
            # :param field -- the honest un-narrowed top -- and Scalar is
            # defined. Guarding on definedness stopped this inference the day
            # the producer started being explicit, leaving every :reader return
            # Scalar and reaching the backend as Coerce[Scalar -> Num], which
            # has no arm. _is_narrowed already states the rule.
            next if _is_narrowed($f->{type});
            my $repr = $store_repr{"$cname\0" . ($f->{fieldix} // -1)} // next;
            $f->{type} = _may_start_undef($f, $graphs) ? 'Scalar' : $repr;
            $inferred++;
        }
    }
    return $inferred;
}

# _stamp_list_assign_targets(\%graphs) -- a scalar target of a list
# assignment with no declaration of its own (`my ($a, $b) = f()`) is read
# from the cell the assignment stores: any scalar, so Scalar, not Unknown
# (pvm 168, 214: a merge or an interpolation over it was refused).
sub _stamp_list_assign_targets ($graphs) {
    for my $g (values %$graphs) {
        for my $n (grep { $_->operation eq 'Assign' && $_->can('targets') && $_->targets } $g->nodes->@*) {
            for my $t ($n->inputs->@[ 0 .. $n->targets - 1 ]) {
                next unless blessed($t) && $t->operation eq 'LexicalAccess' && ( $t->sigil // '' ) eq '$'
                    && !_is_narrowed($t->stamp) && ( $t->stamp // 'Unknown' ) eq 'Unknown'
                    && !defined $t->inputs->[0] && !blessed( $t->mem_in );
                $t->set_stamp('Scalar');
            }
        }
    }
}

# _stamp_field_access_reprs($classes, \%graphs) — set each FieldAccess node's
# representation from its declared field type. The field type comes from the
# class section (4c-1b infers it from the field default); the backend needs a
# repr on the FieldAccess to lower a field read.
sub _stamp_field_access_reprs ($classes, $graphs) {
    # Build (class, fieldix) -> type from the class sections. For an aggregate
    # (ArrayRef/HashRef) field, also record its ELEMENT type from the default's
    # elements -- an `field $items = [10,20,30]` field reads Int elements. A
    # Subscript over a FieldAccess to that field (`$items->[0]`, `$items->@*` in
    # a loop) then carries the element repr (zhi 019f61ad).
    my (%field_type, %field_elem_type, %reader_graph_type);
    for my $cname (keys %$classes) {
        for my $f (($classes->{$cname}{fields} // [])->@*) {
            my $key = "$cname\::" . ($f->{fieldix} // -1);
            $field_type{$key} = $f->{type} if defined $f->{type};

            # A :reader field gets a SYNTHESIZED accessor graph, named
            # Class::fieldname, whose body reads the field through a LexicalAccess
            # rather than the FieldAccess an explicit `method get { return $v }`
            # produces. Same field, same type, different node kind -- and the
            # FieldAccess arm below is the only rule that ever typed it, so the
            # accessor body reached the end of the pipeline untyped.
            #
            # Record (graph name, variable name) -> type so the walk can type
            # it. The variable name is matched too: an accessor graph contains
            # exactly one field read, but keying on the graph alone would type
            # ANY LexicalAccess that appeared there, and a future accessor body with
            # a local would be silently mistyped.
            #
            # The GRAPH key is sigil-free (it names a method) while the stored
            # name keeps its sigil (it is compared against LexicalAccess::name).
            if ($f->{is_reader} && defined $f->{type} && defined $f->{name}) {
                my $accessor = $f->{name} =~ s/^[\$\@\%]//r;
                $reader_graph_type{"$cname\::$accessor"} =
                    { name => $f->{name}, type => $f->{type} };
            }
            # An aggregate default's element repr (widest of its elements).
            if (defined $f->{default_ref}
                    && (my $dg = $graphs->{ $f->{default_ref} })) {
                my ($dret) = $dg->returns->@*;
                my $default = $dret ? $dret->inputs->[0] : undef;
                if (defined $default && blessed($default)
                        && $default->operation =~ /^(?:Array|Hash)Literal$/) {
                    my $er = _element_repr($default);
                    $field_elem_type{$key} = $er if defined $er;
                }
            }
        }
    }

    for my $gname (keys %$graphs) {
        my $g = $graphs->{$gname};
        my $reader = $reader_graph_type{$gname};
        for my $node ($g->nodes->@*) {
            # The :reader accessor's field read (see %reader_graph_type above).
            if ($reader && $node->operation eq 'LexicalAccess'
                    && !_is_narrowed($node->stamp)
                    && $node->name() eq $reader->{name}) {
                $node->set_stamp($reader->{type});
                next;
            }
            # AN AGGREGATE FIELD'S READ is its reference, whatever B::SoN stamped
            # it (Hash or Array for `$h{b}`, Scalar where a foreach walks it).
            if ($node->operation eq 'FieldAccess' && ( !_is_narrowed($node->stamp)
                    || ( ( $node->stamp // '' ) =~ /\A(?:Array|Hash|Scalar)\z/
                         && ( $field_type{ ( $node->field_stash // '' ) . '::' . ( $node->field_index // -1 ) } // '' )
                            =~ /\A(?:Array|Hash)Ref\z/ ) )) {
                my $stash = $node->field_stash // next;
                my $fidx  = $node->field_index;
                my $type  = $field_type{"$stash\::" . ($fidx // -1)} // next;
                $node->set_stamp($type);
                next;
            }
            # A Subscript reading an element out of an aggregate FIELD: its repr
            # is the field's element type (the container is a FieldAccess, not a
            # literal aggregate _element_repr can read). A LITERAL constant index
            # is left for the OOB->Slot path (references R9); only a non-literal
            # index needs this (its own _element_repr sees a FieldAccess).
            if ($node->operation eq 'Subscript' && !_is_narrowed($node->stamp)) {
                my $cont = $node->inputs->[0];
                next unless blessed($cont) && $cont->operation eq 'FieldAccess';
                my $er = $field_elem_type{
                    ($cont->field_stash // '') . '::' . ($cont->field_index // -1) };
                next unless defined $er;
                $node->set_stamp($er);
            }
        }
    }
    return;
}

# _stamp_method_call_reprs($classes, \%graphs, $mop) — set each method Call's repr
# from the resolved callee method's return repr (its body's Return value repr).
# _the_class_with($mop, $name) -> the one `class` of the program, where it
# has method $name, no package declares a sub $name, and no class is empty:
# then any object a method $name is called on is of it. Else undef.
sub _the_class_with ($mop, $name) {
    my @objc = grep { $_->methods || $_->fields || $_->adjust_blocks } $mop->classes;
    return undef unless @objc == 1 && $objc[0]->find_method($name);
    return undef if grep { !$_->methods && !$_->fields && !$_->adjust_blocks && !$_->subs } $mop->classes;
    return undef if grep { my $c = $_; grep { $_->name eq $name } $c->subs } $mop->classes;
    return $objc[0]->name;
}

sub _stamp_method_call_reprs ($graphs, $mop) {
    # Build class::method -> return_repr.
    #
    # THE WIRE IS THE FIRST SOURCE, not the graph walk. The producer computes
    # each method's return type where it built the Return and knows the value
    # node, and ships it in the `method_return_types` sibling map (a sibling
    # because the {methods} value must stay a bare graph-name string that both
    # repos index the graph map with). Re-deriving what was already sent is the
    # recovery-by-scanning that the metadata channel exists to retire.
    #
    # The graph walk REMAINS, for two reasons: the producer sends `Unknown`
    # where it genuinely cannot tell (it works method-by-method and cannot see
    # a caller), and this loader has the whole program, so it can often do
    # better. Measured on plain subs: 11 of 15 agreed, 4 were Unknown-on-wire
    # and derivable here, ZERO disagreed.
    #
    # WHERE BOTH COMMIT AND DISAGREE, THAT IS A DEFECT IN ONE OF THEM. Nothing
    # compared them before, so a divergence would have been silent -- the
    # backend consuming one answer while the metadata channel carried another.
    # Refuse loudly instead.
    my %ret_repr;
    # THROUGH THE PROTOCOL, not the raw records. Every question below is one
    # the MOP already answers: which classes exist, their methods, each
    # method's wire-declared return type (declare_method carries it), and its
    # callee graph. Reaching past the metaobject into the section it was BUILT
    # FROM is what tied inference to deserialization -- and after the seal
    # those records are gone, so the reach is a lifetime bug waiting to happen.
    # ->classes returns Class OBJECTS, not names -- sorted by name here so the
    # walk stays deterministic without a second lookup.
    for my $cls (sort { $a->name cmp $b->name } $mop->classes) {
        my $cname = $cls->name;
        for my $meta ($cls->methods) {
            my $mname = $meta->name;
            # The wire value now rides on the METAOBJECT: declare_method carries
            # method_return_types, mirroring declare_sub. Read it from there, so
            # the LEFT operand of the disagreement die below is the same value
            # every downstream consumer sees. The RIGHT operand stays the graph
            # walk immediately following -- without it the die would degrade
            # into comparing a value against itself and quietly stop firing.
            my $wire = $meta->return_type;
            $ret_repr{"$cname\::$mname"} = $wire
                if _is_narrowed($wire);

            my $g = $meta->graph or next;
            my ($ret) = $g->returns->@*;
            next unless $ret;
            my $val = $ret->inputs->[0];
            next unless defined $val && blessed($val);
            my $repr = $val->stamp;
            # Not merely `defined`: an unnarrowed graph-derived repr is not a
            # second opinion, so it must not be compared against the wire's.
            # `Unknown ne Str` is true and would fire the disagreement die
            # below on a graph that simply has nothing to say yet.
            next unless _is_narrowed($repr);

            # A FIELD ARRAY OR HASH RETURNED WHOLE (`return @k`): the read is
            # stamped what the object holds, a reference to it, and the method
            # returns the array -- the wire's word for it.
            next if $val->operation eq 'FieldAccess' && $wire && $wire =~ /\A(?:Array|Hash)\z/ && $repr eq "${wire}Ref";

            # ORDERED, NOT ALTERNATIVES. `ne` asks whether two lattice points
            # are the same STRING, so `Scalar` on the wire against `Int` from
            # the graph read as a defect in one of them. It is not: Int <:
            # Scalar, the producer said "a scalar", this proved "an Int", and
            # BOTH ARE TRUE. Take the narrower and say nothing.
            #
            # WHY THE PRODUCER SENDS A SUPERTYPE. It compiles ahead of time, so
            # a node it cannot narrow may not ship `Unknown` -- that is a hole
            # in the emitted program, not a missing annotation. A subscript
            # reads ONE slot of an aggregate, always a scalar, so an
            # unnarrowable element read ships `Scalar` (which lowers to %Slot).
            # A field-held literal is exactly that: its elements live in a
            # separate default graph the producer does not cross and this
            # loader does.
            #
            # A REAL CONTRADICTION STILL DIES -- two types on different
            # branches, neither refining the other.
            if (_is_narrowed($wire) && $wire ne $repr) {
                my $wire_narrower
                    = Chalk::Grammar::Perl::TypeLibrary::is_subtype($wire, $repr);
                my $repr_narrower
                    = Chalk::Grammar::Perl::TypeLibrary::is_subtype($repr, $wire);

                if (!$wire_narrower && !$repr_narrower) {
                    die "IR: method $cname\::$mname has return type '$wire' on "
                      . "the wire but '$repr' derived from its graph, and "
                      . "neither refines the other. One of the two is wrong; "
                      . "refusing rather than picking silently.\n";
                }

                # The narrower of the two is the answer. When the WIRE is
                # narrower the graph simply had less to go on, so keep the wire
                # and do not overwrite it with the weaker derivation below.
                if ($wire_narrower) {
                    $ret_repr{"$cname\::$mname"} = $wire;
                    next;
                }

                # The GRAPH is narrower: carry that onto the metaobject too.
                # Target::LLVM reads return_type off the metaobject when it
                # emits the callee's signature, so leaving it at the wider wire
                # value emits a wider return than the call sites stamped below
                # expect. narrow_return_type only ever narrows, so this cannot
                # weaken a type some other pass determined.
                narrow_return_type( $meta, $repr ) if $meta;
            }
            $ret_repr{"$cname\::$mname"} = $repr;
        }

        # A :reader field DOES get a real method -- perl generates it and the
        # producer translates it, so `field $x :reader` in class P ships a
        # graph named `P::x` exactly as an explicit method would (measured).
        #
        # What it does NOT get is an entry in the class's `methods` RECORD,
        # which lists only methods written in the source. So the loop above,
        # which walks $cls->methods, never sees a reader -- and its return repr
        # has to come from THE FIELD instead: the accessor returns the field,
        # so its type is the field's type (filled by _replay_classes from the
        # default or the constructor argument). The method is named after the
        # field, sigil-stripped.
        for my $f ($cls->fields) {
            next unless $f->is_reader && defined $f->type;
            my $rname = ($f->name // '') =~ s/^[\$\@%]//r;
            $ret_repr{"$cname\::$rname"} = $f->type if length $rname;
        }
    }

    # Walk every graph's method Calls and stamp from the resolved callee.
    # Augment $g->nodes (input closure only) with the control-chain nodes: a
    # void method Call (`$c->inc;`) reached only via control_in is otherwise
    # unseen here and hits the backend NO-REPR guard.
    my $stamped = 0;
    for my $g (values %$graphs) {
        my %seen;
        my @nodes = grep { !$seen{ $_->id }++ }
            ($g->nodes->@*, _control_chain_nodes($g));
        for my $node (@nodes) {
            next unless $node->operation eq 'Call';
            next unless ($node->dispatch_kind // '') eq 'method';
            next if ($node->name // '') eq 'new';   # constructor: backend-handled
            # NO EARLY `_is_narrowed` BAILOUT. A method Call's authority is
            # its CALLEE's return type, and the callee can narrow after this
            # Call was first stamped: retiring a vacuous widening inside
            # `method inc { $n += 1 }` moves its body Num -> Int, and the
            # metaobject follows via set_return_type. A Call frozen at the
            # first answer then disagrees with the ABI it calls through, which
            # the backend refuses outright ("node repr=Num disagrees with class
            # 'Counter' vtable ABI return_repr=Int", Context.pm:8687).
            #
            # The resolution below is unchanged; the DOWNWARD-ONLY test lives
            # at the write site, where the callee's answer is actually in hand.
            my $class = $node->class_name // _the_class_with($mop, $node->name // '') // next;
            my $mname = $node->name // '';
            # Resolve through the EDGE. _attach_call_targets has already put the
            # callee's metaobject on the Call, resolved through
            # Chalk::MOP::Class::find_method -- which walks the superclass chain,
            # so an inherited call already names its DECLARING class here. No
            # second, hand-rolled parent walk over the raw wire records.
            #
            # A `:reader` accessor has NO metaobject -- the backend synthesizes
            # it, so no declare_method ever ran for it -- and a reader IS
            # inherited (`Child->new(v=>9)->v` on a `field $v :reader` declared
            # on Base). That case keeps the parent walk over the wire records,
            # which is the only place a reader's owning class is recorded.
            # Measured: without this fallback the inherited reader loses its
            # stamp (Int -> undef) and the backend hits its NO-REPR guard.
            # The edge is the authoritative STARTING point, not a
            # replacement for the walk. Keying only on the declaring class
            # drops the stamp whenever %ret_repr has no entry for it -- and
            # the walk could never run, because the two arms were mutually
            # exclusive on $target. A dropped stamp reaches
            # _lower_call_method's _require_repr and GAPs the WHOLE program.
            my $target = $node->target;
            my $c = ($target && $target->isa('Chalk::MOP::Method'))
                  ? $target->class->name
                  : $class;
            my $repr;
            my %walked;
            while (defined $c && !$walked{$c}++) {
                if (defined(my $r = $ret_repr{"$c\::$mname"})) { $repr = $r; last; }
                my $pc  = $mop->for_class($c);
                my $sup = $pc ? $pc->superclass : undef;
                $c = $sup ? $sup->name : undef;
            }
            defined $repr or next;
            # WRITE ON MOVE, not on visit. The caller loops
            # `while (_stamp_method_call_reprs(...) > 0)`, so a count that
            # rises on every visit never reaches zero and the loop spins
            # forever -- measured: stamped=2 at iteration 1 and still 2 at
            # iteration 600, on a class with two `:param :reader` fields.
            #
            # This is the discipline 6db5dcdc established for
            # _propagate_computed_reprs and missed here, the fifth site. It
            # became reachable when the producer started shipping a reader as
            # a real method (perl5-son 4df7576): before that a :reader had no
            # entry in the class's methods record, so this loop never saw one
            # and could not re-stamp it.
            my $prev = $node->stamp;
            next if defined $prev && $prev eq $repr;

            # DOWNWARD ONLY once a stamp exists. An unnarrowed Call takes the
            # callee's answer outright; a narrowed one moves only to a strict
            # SUBTYPE of what it holds. That keeps this monotone over a finite
            # lattice (so the caller's `while (... > 0)` still terminates) and
            # keeps it forward inference: the Call is typed by its own callee,
            # never widened back by a later, weaker reading.
            next if _is_narrowed($prev)
                && !Chalk::Grammar::Perl::TypeLibrary::is_subtype($repr, $prev);

            $node->set_stamp($repr);
            $stamped++;
        }
    }
    return $stamped;
}

# _classes_in_parent_order($classes) — class names sorted so a parent always
# precedes its children (a child's superclass must already be declared).
sub _classes_in_parent_order ($classes) {
    my @order;
    my %placed;
    my %placing;
    my $place;
    $place = sub ($name) {
        # %placing is the cycle guard, and it must be SEPARATE from %placed:
        # a class is marked placed only AFTER its parent is, so on a cyclic
        # chain %placed alone never stops the descent and the walk recurses
        # until memory is exhausted -- not a catchable error, just a dead
        # process. The loader is defensive over JSON of unknown provenance, so
        # a malformed wire must fail in a way a caller can catch.
        #
        # The MOP OBJECT graph cannot cycle (superclass is constructor-only and
        # parents are declared first); the risk is one layer earlier, on the raw
        # wire records. _stamp_method_call_reprs already guards the same
        # {parent} chain this way.
        return if $placed{$name} || $placing{$name}++;
        my $parent = $classes->{$name}{parent};
        $place->($parent) if defined $parent && exists $classes->{$parent};
        $placed{$name} = 1;
        push @order, $name;
    };
    $place->($_) for sort keys %$classes;
    return @order;
}

1;
