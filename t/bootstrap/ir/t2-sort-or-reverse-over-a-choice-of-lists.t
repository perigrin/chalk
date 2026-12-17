# ABOUTME: sort or reverse over a choice of lists (`sort ref $n ? values %$n : @$n`) takes every operand
# ABOUTME: as list items, so the choice is read as a list, the arm taken's -- not refused as a scalar.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (loader-checks-a-place.t, Chalk::IR::Serialize::
# WireInvariant::check's `sort { ... } ref $ns eq 'HASH' ? values $ns->%* :
# $ns->@*`): list_only refused "a choice of lists taken as a scalar (Call)".
# A builtin's first operand may be a scalar (push's array, join's
# separator), but each of sort's and reverse's is an item of its list.

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; sub f ($ns) { my @n = sort { $a <=> $b } ref $ns eq "HASH" ? values $ns->%* : $ns->@*; return "@n" } print f([3,1,2]), " ", f({a=>9,b=>4}), "\n";},
      'a sort with a block over a choice of a hash\'s values and an array' ],
    [ q{use v5.36; sub f ($ns) { my @n = sort ref $ns eq "HASH" ? values $ns->%* : $ns->@*; return "@n" } print f([3,1,2]), " ", f({a=>9,b=>4}), "\n";},
      'a plain sort over the same choice' ],
    [ q{use v5.36; sub f ($ns) { my @n = reverse ref $ns eq "HASH" ? values $ns->%* : $ns->@*; return scalar @n } print f([3,1,2]), " ", f({a=>9,b=>4}), "\n";},
      'a reverse over the same choice, counted' ],
    # (the hash deref `values $ns->%*` was read in its arm, before the
    # comparator: settled, not "a read through a reference waiting across a
    # sort comparator" -- WireInvariant::check's own shape)
    [ q{use v5.36; sub f ($g) { my $ns = $g->{nodes} // []; my @n = sort { $a->{id} <=> $b->{id} } ref $ns eq "HASH" ? values $ns->%* : $ns->@*; return join ",", map { $_->{id} } @n } print f({ nodes => [{id=>3},{id=>1}] }), " ", f({ nodes => {x=>{id=>9},y=>{id=>4}} }), " [", f({}), "]\n";},
      'a sort with a comparator over a choice whose arm reads a hash through a reference' ],
);

for my $case (@same) {
    my ($src, $name) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
