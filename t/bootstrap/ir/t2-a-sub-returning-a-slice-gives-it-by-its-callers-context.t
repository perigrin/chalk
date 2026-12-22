# ABOUTME: A sub whose value is a slice gives it by its caller's context: its elements in a list, its
# ABOUTME: last element in a scalar (undef for an empty slice) -- as perl does.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm: `my $targets =
# sub ($n) { ( $n->{inputs} // [] )->@[ 0 .. ... ] }`).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $pre = q{use v5.36; my @a = (10, 20, 30); my %h = (a => 1, b => 2); };
my @same = (
    [ q{my $f = sub ($n) { @a[ 0 .. $n - 1 ] }; my @l = $f->(2); my $s = $f->(2); say "@l|$s";}, 'an array slice' ],
    [ q{my $g = sub ($r) { ( $r // [] )->@[ 0 .. 1 ] }; my @m = $g->([7, 8, 9]); my $t = $g->([7, 8, 9]); say "@m|$t";}, 'a slice through a reference' ],
    [ q{my $k = sub { @h{qw(a b)} }; my @p = $k->(); my $q = $k->(); say "@p|$q";}, 'a hash slice' ],
    [ q{sub e { @a[ 1 .. 0 ] } my $z = e(); my @y = e(); say defined $z ? $z : 'u', "|", scalar(@y);}, 'an empty slice: undef, the empty list' ],
    [ q{my $f = sub ($n) { @a[ 0 .. $n - 1 ] }; say join ",", map { $_ * 2 } $f->(3);}, 'handed on to map' ],
);
for my $case (@same) {
    my ( $prog, $name ) = @$case;
    my $r = tap( $pre . $prog );
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
