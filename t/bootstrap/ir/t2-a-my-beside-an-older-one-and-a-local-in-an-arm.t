# ABOUTME: Two silent wrong answers: `($x, my $z) = f()` left $x at its old value, and a block
# ABOUTME: in an `if` arm put back the arm's own `local` too, not only the block's.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

# B::SoN took one `my` among a list assignment's targets for a list of new
# variables, and gave no older one its value. An arm's walk ended a bare block
# by restoring every `local` it held.
my @cases = (
    [ 'a call beside a `my`'    => 'sub f { return (2, 3) } my $x = 1; ($x, my $z) = f(); print "$x$z\n"; my $y = 4; (my $q, $y) = f(); print "$q$y\n";' ],
    [ 'two calls'               => 'sub f ($n) { return $n + 1 } my $x = f(0); ($x, my $z) = (f(1), f(2)); print "$x$z\n";' ],
    [ 'out of @_'               => 'sub g { my $x = 1; ($x, my $y) = @_; return "$x$y" } print g(5, 6), g(7), "\n";' ],
    [ 'out of an array'         => 'my @a = (8, 9); my $x = 1; ($x, my @r) = @a; print "$x@r\n"; ($x, my $k) = @a[1, 0]; print "$x$k\n";' ],
    [ 'in a loop'               => 'sub f ($n) { return ($n, $n * 2) } my ($x, $t) = (0, 0); for my $i (1 .. 3) { ($x, my $d) = f($i); $t += $x + $d } print "$x $t\n";' ],
    [ 'captured'                => 'sub f { return (2, 3) } my $x = 1; my $c = sub { return $x }; ($x, my $z) = f(); print $c->(), "$z\n";' ],
    [ 'a local in an arm'       => 'our ($x, $y) = (1, 1); sub see { print "$x$y " } if (time) { local $x = 2; { local $y = 3; see() } see(); print "in " } see(); print "\n";' ],
    [ 'a local, two blocks in'  => 'our $x = 1; sub see { print "$x " } if (time) { local $x = 2; { local $x = 3; { local $x = 4; see() } see() } see() } see(); print "\n";' ],
    [ 'a local, a while in it'  => 'our $x = 1; sub see { print "$x " } my $n = 2; if (time) { local $x = 2; while ($n--) { local $x = 5; see() } see() } see(); print "\n";' ],
);
same @$_ for @cases;
done_testing;
