# ABOUTME: T2's output is the same on every run, whatever order perl gives a hash's keys in: the compiled
# ABOUTME: T2 is checked by its output being perl's T2's, byte for byte.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

my ( $pfh, $pl ) = Chalk::Test::Temp->file('.pl');
print $pfh <<'P';
use v5.42;
use experimental 'class';
class K {
    method m ($a, $b, $c, $d, $e = 5, %o) { return join ',', $a, $b, $c, $d, $e, map { "$_$o{$_}" } sort keys %o }
}
class L { method n { 1 } }
class M { method n { 2 } }
class N { method n { 3 } }
our %h = (a => 1, b => 2, c => 3);
sub g ($x) { local $h{a} = $x; local $h{b} = $x; local $h{c} = $x; return join ',', map { $h{$_} } sort keys %h }
print map({ $_->new->n } qw(L M N)), "\n";
print K->new->m(1, 2, 3, 4, 6, z => 7), "\n", g(9), "\n", g(8), "\n";
P
close $pfh;
my ( $lfh, $lower ) = Chalk::Test::Temp->file('.pl');
print $lfh <<'P';
use 5.42.0;
use Chalk::CodeGen::Pipeline;
open my $fh, '<:raw', $ARGV[0] or die $!;
my ($units) = Chalk::CodeGen::Pipeline->new->run_detail( do { local $/; <$fh> },
    sub ( $g, $m ) { [ 'main::__PROGRAM__', $g->{'main::__PROGRAM__'}->returns->[0] ] }, program_mode => 1 );
print $units->[0]{ll} // $units->[0]{path_why};
P
close $lfh;
my ( $wfh, $wire ) = Chalk::Test::Temp->file('.wire');
close $wfh;
system("PERL5LIB=$SON:\$PERL5LIB $^X -MO=-q,SoN,sereal $pl > $wire 2>/dev/null");

my %seen;
for my $seed ( 1 .. 6 ) {
    local $ENV{PERL_HASH_SEED} = $seed;
    my $ir = qx($^X -Ilib -It/lib $lower $wire 2>&1);
    like $ir, qr/define internal %Slot \@f_K_m/, "seed $seed: lowered" or last;
    $seen{$ir}++;
}
is scalar( keys %seen ), 1, 'six runs, one output';

done_testing;
