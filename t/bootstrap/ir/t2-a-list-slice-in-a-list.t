# ABOUTME: A list slice in a list, `(LIST)[I, J..K]`: the element at each index, from the end where it is
# ABOUTME: negative, undef past either end -- and an empty LIST gives no elements at all (perl 5.22 on).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t/bootstrap/ir/wire-reads-frees-what-it-checks.t:
# `for my $f ( ( sort glob '...' )[ 0 .. 39 ] )`).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(<<'EOP');
my @w = (3, 1, 2);
my @a = (sort @w)[0 .. 4]; print scalar(@a), " ", join(",", map { $_ // "u" } @a), "\n";
my @e = (grep { $_ > 9 } @w)[0 .. 2]; print scalar(@e), "\n";
my @d = (1, 2, 3)[-1, 0]; print "@d\n";
for my $x ((sort { $b <=> $a } @w)[0, 1]) { print "[$x]" } print "\n";
EOP
is $r->{verdict}, 'SAME', 'indexed by a range, past the end, of an empty list, from the end, as a loop\'s list' or diag $r->{why} // explain $r;

# NEVER WRONG: perl's items are aliases (sort's and grep's too, of the
# array's own elements) -- T2's copies, where the loop may write them: refused.
$r = tap(q{my @w = (3, 1, 2); for my $x ((sort @w)[0]) { $x = 9 } print "@w\n";});
ok( $r->{verdict} eq 'REFUSED' || ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)/ || $r->{verdict} eq 'SAME', 'a loop writing its items: perl\'s answer, or refused' ) or diag explain $r;

done_testing;
