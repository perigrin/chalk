# ABOUTME: `return ($x, (($x) = ($y)))` returns the list assign's targets. As an item of a returned list B::SoN
# ABOUTME: handed on the assign itself, read as its count: 5,1 for 5,5.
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
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

my $p = 'my $x = 1; my $y = 5; our $g = 2; my @a = (1, 2); ';
same 'a file my'             => $p . 'sub r { return ($x, (($x) = ($y))) } print join(",", r()), "\n";';
same 'no return'             => $p . 'sub r { ($x, (($x) = ($y))) } my @l = r(); print "@l\n";';
same 'two targets'           => 'sub r { my ($x, $y) = (1, 5); return ($x, (($x, $y) = ($y, $x))) } print join(",", r()), "\n";';
same 'more values than targets' => $p . 'sub r { return (3, (($x) = (8, 9, 10))) } print join(",", r()), "\n";';
same 'in scalar context'     => $p . 'sub r { return (3, (($x) = (8, 9, 10))) } my $n = r(); print "$n\n";';
same 'both ways'             => $p . 'sub r { return (3, (($x) = (8, 9))) } my $n = r(); my @l = r(); print "$n @l\n";';
same 'alone'                 => $p . 'sub r { return (($x) = (8, 9)) } my $n = r(); my @l = r(); print "$n @l\n";';
done_testing;
