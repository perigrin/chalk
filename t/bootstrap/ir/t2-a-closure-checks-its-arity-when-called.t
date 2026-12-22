# ABOUTME: A closure with a signature, called through a code value with a count T2 cannot see,
# ABOUTME: checks the count when called (a run-time stop where perl would die): never a wrong answer.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm, check's
# $is_place_use: `__SUB__->(@$_)` over pairs, a count T2 cannot see).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(<<'EOP');
use v5.36;
my %kids = (a => [qw(b c)], b => [], c => [qw(d)], d => [], e => [qw(x)]);
my %leaf = (b => 1, d => 1);
my $ok = sub ($c, $i) {
    return 1 if $leaf{$c};
    my @u = map { [ $_, $i + 1 ] } ( $kids{$c} // [] )->@*;
    return ( @u && !grep { !__SUB__->(@$_) } @u ) ? 1 : 0;
};
print join(",", map { $ok->(@$_) } [ 'a', 0 ], [ 'c', 0 ], [ 'e', 0 ]), "\n";
EOP
is $r->{verdict}, 'SAME', 'a closure called with a list of the right count' or diag $r->{why} // explain $r;

$r = tap(<<'EOP');
use v5.36;
package Walk;
my $g = sub ($x, $y) { $x + $y };
for my $l ([1], [1, 2], [1, 2, 3]) {
    my $r = eval { $g->(@$l) };
    print defined $r ? "$r\n" : "died: $@";
}
EOP
isnt $r->{verdict}, 'DIFFERS', 'too few or too many: stopped, never a wrong answer' or diag explain $r;

# A CLOSURE T2 CANNOT PIN (passed out, or stored in an array literal)
# and a call of a code value T2 cannot trace with another count: the call may be the closure's, so its entry
# checks the count -- no refusal where perl would run. (FOUND SELF-HOSTING
# t/bootstrap/ir/loader-checks-a-place.t: `[ 'what', sub ($n) { ... } ]`
# beside WireInvariant's three-argument `$gap->(...)`.)
$r = tap(<<'EOP');
use v5.36;
sub apply3 ($f) { $f->(1, 2, 3) }
my $add3 = sub ($a, $b, $c) { $a + $b + $c };
print apply3($add3), "\n";
for my $case ([ "x", sub ($n) { $n * 2 } ]) { my ($w, $f) = @$case; print $w, $f->(5), "\n" }
EOP
is $r->{verdict}, 'SAME', 'an unpinned closure beside a call of another count' or diag $r->{why} // explain $r;

# NEVER WRONG: the call does reach a closure of another count -- perl dies.
$r = tap(q{use v5.36; sub apply3 ($f) { $f->(1, 2, 3) } print apply3(sub ($n) { $n }), "\n";});
ok( $r->{verdict} eq 'REFUSED' || ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)|refused at run time/, 'a call of the wrong count reaching it: refused or stopped, loudly' ) or diag explain $r;

done_testing;
