# ABOUTME: Layer 2 of the return type -- the loader carries the producer's
# ABOUTME: declaration onto MOP::Sub and may only NARROW it, never weaken it.

use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";

plan skip_all => "perl5-son not found" unless -f "$SON/B/SoN.pm";
plan skip_all => "perl 5.44 not found" unless -x $PERL;

use Chalk::IR::Loader ();

# The producer DECLARES (layer 1, perl5-son t/sub-return-type.t). The loader
# CARRIES that declaration onto the metaobject, and may replace `Unknown` with
# something narrower once inference runs -- but must NEVER replace a determined
# type with a weaker one.
#
# `Unknown` is the sound top: everything is a subtype of it, so a naive join
# lets it swallow a known type (measured: join(Int,Unknown) = Unknown). That
# weakening is exactly what this layer forbids.
sub sub_meta ( $program, $class, $name ) {
    my ( $fh, $tmp ) = Chalk::Test::Temp->file('.pl');
    print $fh $program;
    close $fh;
    my $json = qx($PERL -I$SON -MO=SoN,sereal,package=main $tmp 2>/dev/null);
    return undef unless $json =~ /\S/;
    my $graphs = Chalk::IR::Loader->load($json);
    my $mop = (values %$graphs)[0]->mop;
    my $cls = $mop && $mop->for_class($class) or return undef;
    my ($s) = grep { $_->name eq $name } $cls->subs;
    return $s;
}

subtest 'a determined return type reaches the metaobject' => sub {
    my $s = sub_meta( 'sub f { 42 } print f(), "\n";', 'main', 'f' );
    ok $s, 'sub f has a metaobject' or return;
    is $s->return_type, 'Int', 'the producer-declared Int reached MOP::Sub';
};

subtest 'a Str-returning sub carries Str' => sub {
    my $s = sub_meta( 'sub f { "hi" } print f(), "\n";', 'main', 'f' );
    ok $s, 'recorded' or return;
    is $s->return_type, 'Str', 'declared Str reached MOP::Sub';
};

# A return no more is known of than that it is a scalar must arrive as `Scalar`,
# NOT as undef. An absent field is not a type; it forces every consumer to
# invent a meaning, which is the defect this whole arc keeps hitting.
# A list is any number of arguments: which parameter the one after it is, no one knows.
subtest 'an argument after a list types no parameter by its own type' => sub {
    my $s = sub_meta( 'use v5.42; sub g { return ( 1, "abc" ) } sub f ( $x, $y, $z = 0 ) { return $z ? $y : $x } print f( g(), 5 ), "\n";', 'main', 'f' );
    ok $s, 'sub f has a metaobject' or return;
    my ($y) = grep { $_->operation eq 'Parameter' && $_->index == 1 } $s->graph->nodes->@*;
    ok $y, 'f reads its second parameter' or return;
    is $y->stamp_name, 'Str', q{"abc" reaches $y, not the 5};
};

subtest 'a return type no more is known of arrives as Scalar, not undef' => sub {
    my $s = sub_meta(
        'sub fib { my $n = shift; $n < 2 ? $n : fib($n-1) + fib($n-2) } print fib(10), "\n";',
        'main', 'fib' );
    ok $s, 'sub fib has a metaobject' or return;
    is $s->return_type, 'Scalar',
        'Scalar is carried as a value, not collapsed to undef';
};

# ---------------------------------------------------------------------------
# THE WIRE AND THE GRAPH ARE ORDERED, NOT ALTERNATIVES.
#
# _stamp_method_call_reprs compares the producer's declared return type against
# the one it derives from the graph, and dies when they differ. It compared them
# with `ne`, which asks whether two lattice points are the SAME STRING -- so
# `Scalar` on the wire against `Int` from the graph read as a defect in one of
# them. It is not: `Int <: Scalar`. The producer said "a scalar", the loader
# proved "an Int", and BOTH ARE TRUE. The narrower one wins; nothing is wrong.
#
# WHY THE PRODUCER SENDS A SUPERTYPE AT ALL. It compiles ahead of time, so a
# node it cannot narrow may not be left `Unknown` -- that is a hole in the
# emitted program rather than a missing annotation. A subscript reads ONE slot
# of an aggregate, which is always a scalar, so an unnarrowable element read
# ships `Scalar` and lowers to %Slot. This case is exactly that: the elements
# live in a separate default graph the producer does not cross, and this loader
# does.
#
# THE DIE MUST SURVIVE for genuinely unrelated types, which is the second
# subtest. A check that accepts everything is not a check.
sub method_meta ( $program, $class, $name ) {
    my ( $fh, $tmp ) = Chalk::Test::Temp->file('.pl');
    print $fh $program;
    close $fh;
    my $json = qx($PERL -I$SON -MO=SoN,sereal,package=main,package=$class $tmp 2>/dev/null);
    return undef unless $json =~ /\S/;
    return Chalk::IR::Loader->load($json);
}

subtest 'a wire SUPERTYPE is narrowed by the graph, not refused' => sub {
    my $graphs = eval {
        method_meta( <<'SRC', 'Bag', 'first' ) };
use 5.42.0;
use feature 'class';
no warnings 'experimental::class';
class Bag {
    field $items = [10, 20, 30];
    method first { $items->[0] }
}
say(Bag->new->first);
SRC
    my $err = $@;
    is $err, '', 'a wire Scalar against a graph-derived Maybe[Int] loads without refusing'
        or diag "refused with: $err";
    ok $graphs, 'the graph set loaded' or return;

    # The CALL SITE is what this function governs: %ret_repr feeds the stamp on
    # every method Call, and that is what the backend lowers. The narrower of
    # the two must win there.
    my ($call) = grep {
        $_->operation eq 'Call' && ( $_->name // '' ) eq 'first'
    } map { ( $_->nodes->@* ) } values %$graphs;
    ok $call, 'the call to Bag::first exists' or return;
    # (Maybe[Int]: the flow analysis does not yet see that element 0 is there.)
    is $call->stamp_name, 'Maybe[Int]',
        'the NARROWER of the two wins -- the graph refines the wire';

    # THE METAOBJECT KEEPS THE WIRE'S Scalar: it is the callee's ABI. The
    # call is made at that type and unboxed to the node's type at the call site
    # (d09d286f; ir/call-at-the-abi-unbox-at-the-node.t). Narrowing the callee
    # to match the node was tried and reverted -- it read 11.0's bits as an
    # i64. The body has one machine type; the refinement lives at the node.
    my $mop = (values %$graphs)[0]->mop;
    my $cls = $mop && $mop->for_class('Bag') or return fail 'Bag has no metaobject';
    my $m = $cls->find_method('first') or return fail 'Bag::first has no metaobject';
    is $m->return_type, 'Scalar',
        'the metaobject keeps the wire Scalar, the ABI the call is made at';
};

# BILATERAL. The check exists to catch a real contradiction, and widening it to
# a subtype test must not disable it. Two types on different branches of the
# lattice (neither a subtype of the other) still refuse.
subtest 'genuinely unrelated types still refuse' => sub {
    use Chalk::Test::Types;
    my $sub = \&Chalk::Test::Types::below;

    ok $sub->( 'Int', 'Scalar' ), 'Int <: Scalar -- the case above, reconcilable';
    ok !$sub->( 'Code', 'Array' ), 'Code is not <: Array';
    ok !$sub->( 'Array', 'Code' ), 'and Array is not <: Code -- unrelated, must refuse';
};

done_testing;
