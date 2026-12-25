# ABOUTME: A closure over a signature's slurpy array or hash: the variable the sub itself reads and writes.
# ABOUTME: (`sub f (@t) { my $g = sub ($i) { $t[$i] }; push @t, 9; ... }`)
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
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f (@t) { my $g = sub ($i) { $t[$i] }; push @t, 9; return $g->(0) . $g->(2) . "@t" } print f(4, 5), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($x, %h) { my $g = sub ($k) { $h{$k}++ }; $g->("a"); $g->("b"); return join ",", $x, map { "$_$h{$_}" } sort keys %h } print f(4, a => 5), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
