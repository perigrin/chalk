# ABOUTME: A call that passes a list (`f(@l)`, `f(g())`) into a sub with a signature: its parameters by place, and
# ABOUTME: perl's too few / too many arguments where the list has another count.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class'; no warnings; $src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{sub cn ($x, $xs, $y, $ys) { return "$x$xs$y$ys" } sub f ($x, $y) { return join ",", map { my ( $xv, $xs ) = @$_; map { cn( $xv, $xs, @$_ ) } [ $y->[0], -1 ], [ $y->[1], 1 ] } [ $x->[0], -1 ], [ $x->[1], 1 ] } print f([1,2],[3,4]), "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
sub cn ($x, $y) { return "$x$y" }
my $l = [2]; print cn(1, @$l), "\n";
my $r = eval { cn(1, @$l, @$l) }; print $r // "d:$@";
$r = eval { cn(@$l) }; print $r // "d:$@";
my @e; print cn(@e, 3, @e, 4, @e), "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
sub cn ($x, $y = 7) { return "$x$y" }
my $l = [2]; print cn(1, @$l), cn(@$l), "\n"; my $e = [];
my $r = eval { cn(1, @$l, @$l) }; print $r // "d:$@";
$r = eval { cn(@$e) }; print $r // "d:$@";
},
    q{use v5.42; use experimental "class"; no warnings;
sub cn { my ($x, $y) = @_; return "$x" . ($y // "u") }
my $l = [2,3]; print cn(@$l), cn(1, @$l), cn(@$l[1], @{[]}), "\n";
sub two { return (4, 5) } sub cs ($p, $q) { "$p-$q" } print cs(two()), cs(0, scalar(@$l)), "\n"; my $r = eval { cs(1, two()) }; print $r // "d:$@";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
