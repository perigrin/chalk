# ABOUTME: `(($x = 7) =~ s/7/8/r)` is one value in a list. Where $x is an item too (kept in memory), B::SoN
# ABOUTME: left what was assigned on its stack beside the new string: `f($x, (($x = 7) =~ s/7/8/r))` passed 7,7,8.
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

my $p = 'my $x = 1; my $y = 5; my %h = (k => 1); our $g = 1; sub f { join(",", map { $_ // "u" } @_) } ';
same 'an argument beside it'  => $p . 'print f($x, (($x = 7) =~ s/7/8/r)), "|$x\n";';
same 'a join'                 => $p . 'print join(",", $x, (($x = 7) =~ s/7/8/r)), "|$x\n";';
same 'an array'               => $p . 'my @l = (3, $x, (($x = 7) =~ s/7/8/r), 4); print "@l|$x\n"; my $r = \$x;';
same 'an op-assign'           => $p . 'print f($x, (($x += 6) =~ s/7/8/r)), "|$x\n";';
same 'a computed replacement' => $p . 'print f($x, (($x = 7) =~ s/7/$y/r)), "|$x\n";';
same 'a package scalar'       => $p . 'print f($g, (($g = 7) =~ s/7/8/r)), "|$g\n";';
same 'a hash element'         => $p . 'print f($h{k}, (($h{k} = 7) =~ s/7/8/r)), "|$h{k}\n";';
same 'a foreach'              => $p . 'for my $e ($x, (($x = 7) =~ s/7/8/r)) { print "$e," } print "|$x\n";';
same 'returned'               => $p . 'sub r { return ($x, (($x = 7) =~ s/7/8/r)) } print join(",", r()), "|$x\n";';
same 'in place'               => $p . 'print f($x, (($x = 7) =~ s/7/8/)), "|$x\n";';
same 'no assignment'          => $p . 'print f($x, $x =~ s/1/8/r, $h{k} =~ s/1/9/r), "|$x\n";';
done_testing;
