# ABOUTME: Chalk::Impl::Scalar, ::Array and ::Hash -- the metaclasses of every
# ABOUTME: plain container -- answer the container protocol as perl's own do.

use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Impl::Scalar ();
use Chalk::Impl::Array ();
use Chalk::Impl::Hash ();

# A read or a store of a container means its metaclass's FETCH or STORE
# (docs/memory/the-graph-is-described-by-the-mop.md). These three describe the
# plain ones; a target may lower them to a plain load and store, but what they
# answer is what that load and store must answer.

subtest 'a Scalar holds what was stored, undef before' => sub {
    my $s = Chalk::Impl::Scalar->new;
    is $s->FETCH, undef, 'undef before any store';
    $s->STORE(42);
    is $s->FETCH, 42, 'the stored value';
    $s->STORE(undef);
    is $s->FETCH, undef, 'a store of undef';
};

subtest 'an Array answers as perl\'s' => sub {
    my $a = Chalk::Impl::Array->new;
    my @p;
    is $a->FETCHSIZE, scalar @p, 'empty';
    $a->PUSH( 1, 2, 3 ); push @p, 1, 2, 3;
    $a->STORE( 5, 'x' ); $p[5] = 'x';
    is $a->FETCHSIZE, scalar @p, 'a store past the end grows it';
    is $a->FETCH($_), $p[$_], "element $_" for 0 .. 6;
    is !!$a->EXISTS(4), !!exists $p[4], 'a hole does not exist';
    is $a->POP, pop @p, 'pop';
    is $a->SHIFT, shift @p, 'shift';
    $a->UNSHIFT( 'a', 'b' ); unshift @p, 'a', 'b';
    is_deeply [ $a->SPLICE( 1, 2, 'y' ) ], [ splice @p, 1, 2, 'y' ], 'splice returns what it removed';
    $a->STORESIZE(2); $#p = 1;
    is_deeply [ map { $a->FETCH($_) } 0 .. $a->FETCHSIZE - 1 ], \@p, 'what remains';
    is $a->DELETE(1), delete $p[1], 'delete';
    $a->CLEAR; @p = ();
    is $a->FETCHSIZE, 0, 'clear';
};

subtest 'a Hash answers as perl\'s' => sub {
    my $h = Chalk::Impl::Hash->new;
    my %p;
    ok !$h->SCALAR, 'empty is false';
    $h->STORE( $_, uc ) for qw(a b c); $p{$_} = uc for qw(a b c);
    is $h->FETCH('b'), $p{b}, 'fetch';
    is $h->FETCH('z'), undef, 'a missing key';
    ok !$h->EXISTS('z'), 'a missing key does not exist';
    my @keys;
    for ( my $k = $h->FIRSTKEY; defined $k; $k = $h->NEXTKEY($k) ) { push @keys, $k }
    is_deeply [ sort @keys ], [ sort keys %p ], 'its keys, each once';
    is $h->DELETE('a'), delete $p{a}, 'delete returns the value';
    is $h->SCALAR, scalar %p, 'in scalar context, its count';
    $h->CLEAR;
    ok !$h->SCALAR, 'clear';
};

done_testing;
