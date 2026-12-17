# ABOUTME: a parameter a closure captures after the sub's memory has merged (a choice, a sort) is
# ABOUTME: found as the variable its cell holds -- not refused as one not kept in memory.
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
# WireInvariant::check's `$gap` capturing `$name`): the cell's variable is
# found walking back from where the cell is made to its store; the walk
# stopped at a memory Phi (the merge after `ref $ns eq 'HASH' ? values
# $ns->%* : $ns->@*`) and at a read through a reference.

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.42; use experimental 'class'; class K { method check ($name, $g) { my $ns = $g->{nodes} // []; my @nodes = sort { $a->{id} <=> $b->{id} } ref $ns eq "HASH" ? values $ns->%* : $ns->@*; my %by = map { ( $_->{id} => $_ ) } @nodes; my $gap = sub ($r, $n, $why) { die "GAP $r: $name: $n->{id} $why\n" }; my $say = sub ($id) { my $x = $by{ $id // '' }; $x ? "n$id" : 'nothing' }; for my $n (@nodes) { $gap->("L1", $n, "has " . $say->($n->{id})) if $n->{id} > 5 } return scalar @nodes } } print K->new->check("x", { nodes => [ { id => 1 }, { id => 2 } ] }), "\n"; print eval { K->new->check("y", { nodes => { a => { id => 9 } } }) } // $@;},
      'WireInvariant::check\'s shape: a method parameter captured after a choice and a sort' ],
);

for my $case (@same) {
    my ($src, $name) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
