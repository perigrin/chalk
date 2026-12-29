# ABOUTME: `($x =~ /(\d+)/)[0]` is the capture: a list slice takes the match as a list. T2 gave the match's truth, 1,
# ABOUTME: silently, so a sort by a number in a name sorted nothing.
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

same 'one capture'            => 'my $x = "ab"; my $y = ($x =~ /(a)/)[0]; print "$y\n";';
same 'the second of two'      => 'my $x = "ab12"; print +($x =~ /([a-z]+)(\d+)/)[1], "\n";';
same 'from the end'           => 'my $x = "ab12"; print +($x =~ /([a-z]+)(\d+)/)[-1], "\n";';
same 'two of them, swapped'   => 'my $x = "ab12"; my ($p, $q) = ($x =~ /(a)(b)/)[1, 0]; print "$p$q\n";';
same 'no capture group'       => 'my $x = "ab12"; print +($x =~ /1/)[0], "\n";';
same 'no match'               => 'my $x = "ab12"; print +($x =~ /zz(\d)/)[0] // "u", "\n";';
same 'a group that took no part' => 'my $x = "b"; print +($x =~ /(a)?(b)/)[0] // "u", ($x =~ /(a)?(b)/)[1], "\n";';
same 'of $_'                  => 'print join(",", map { (/(\d+)/)[0] } qw(a1 b22)), "\n";';
same 'with another item'      => 'my $x = "ab"; print +("z", $x =~ /(a)(b)/)[2], "\n";';
same 'scalar() keeps its truth' => 'my $x = "ab"; print +(scalar($x =~ /(b)/), 5)[0], "\n";';
same 'compared'               => 'my $x = "ab"; print +($x =~ /(a)/)[0] eq "a" ? "y" : "n", "\n";';
same 'returned'               => 'sub f ($s) { return ($s =~ /(\d+)/)[0] } print f("x10"), "\n";';
same 'a foreach over it'      => 'my $x = "a"; sub c { $x = "z"; "c" } for my $e (($x =~ /(a)/)[0]) { c(); print $e // "u", "\n" }';
same 'a sort by it'           => 'my @s = sort { ($a =~ /(\d+)/)[0] <=> ($b =~ /(\d+)/)[0] } qw(f10 f9 f100 f1); print "@s\n";';
done_testing;
