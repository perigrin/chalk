# ABOUTME: Kildall's store discipline -- a fixpoint write JOINS the old value,
# ABOUTME: it never overwrites. Without that a stamp can move SIDEWAYS forever.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::Test::Types ();
my $join = \&Chalk::Test::Types::joined;

subtest 'a join that folds the old value is MONOTONE -- it only ascends' => sub {
    # Kildall 1973 step A4: the store is `P_N AND P_i` -- a meet with the old
    # stored value (a JOIN in this lattice's orientation), never a raw
    # overwrite -- and it happens only when the result differs from the old.
    # The change guard alone is HALF the proof; folding is the other half.
    #
    # Sideways movement is what folding prevents. Int and Undef are
    # incomparable-ish siblings under Scalar: without folding, a node stamped
    # Int whose inputs later say Undef would be REWRITTEN to Undef, and could
    # be rewritten back -- neither is a fixpoint.
    is($join->('Int', 'Undef'), 'Maybe[Int]',   # Scalar until Maybe[T], 2026-11-09
       'joining the two gives their upper bound, which is stable');

    # Folding makes each successive store >= the last, so the sequence is an
    # ascending chain in a lattice of height ~6 and must halt.
    my $prev = 'Int';
    my $next = $join->($prev, 'Undef');
    is($next, 'Maybe[Int]', 'Int then Undef ascends to Maybe[Int]');
    is($join->($next, 'Int'), 'Maybe[Int]',
       'and a later Int does NOT drag it back down -- the chain is monotone');
};

done_testing;
