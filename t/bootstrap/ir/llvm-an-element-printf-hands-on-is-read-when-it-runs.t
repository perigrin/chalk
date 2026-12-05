# ABOUTME: printf hands on an element's SV and reads it when it runs: a later operand's call that stores the
# ABOUTME: element is seen (perl's `9-c`). B::SoN -> chalk -> lli == perl, or a refusal by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Audit 8, R6 (tra368, trs148): printf's operands are flagged OPf_MOD, so the
# element was never noted for a read where printf runs, and was refused.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

my @refusable;
while ( my $line = <DATA> ) {
    chomp $line;
    next unless $line =~ /\S/;
    if ( $line eq '--' ) { @refusable = (1); next }
    my ( $v, $why ) = verdict($line)->@*;
    if (@refusable) { ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /GAP/, "perl's answer or a refusal by name: $line" ) or diag "$v $why"; next }
    is( $v, 'SAME', "perl's answer: $line" ) or diag $why;
}

done_testing;

__DATA__
my @x = (1, 2); sub c { $x[1] = 9; "c" } printf("%s-%s-%s\n", $x[1], c(), "z");
my @x = (1, 2); sub c { $x[1] = 9; "c" } printf("%s-%s\n", $x[1], c());
my %h = (k => 1); sub c { $h{k} = 9; "c" } printf("%s-%s\n", $h{k}, c());
my $x = 1; sub c { $x = 9; "c" } printf("%s-%s\n", $x, c());
my @x = (1, 2); sub c { $x[1] = 9; "c" } print($x[1], c(), "\n");
my @x = (1, 2); my $i = 1; sub c { $x[$i] = 9; "c" } printf("%s-%s\n", $x[$i], c());
my $r = [1, 2]; sub c { $r->[1] = 9; "c" } printf("%s-%s\n", $r->[1], c());
my @x = (1, 2); sub c { $x[5] = 9; "c" } printf("%s-%s\n", $x[5], c());
my %h = (); sub c { $h{k} = 5; "c" } printf("%s-%s\n", $h{k}, c());
my @x = (1, 2); sub c { $x[-1] = 9; "c" } printf("%s-%s\n", $x[-1], c());
my @x = (1, 2); sub c { $x[1] = 9; "c" } printf("%s-%s-%s\n", $x[1], c(), $x[1]);
--
my @x = (1, 2); sub c { $x[1] = 9; "c" } my $s = sprintf("%s-%s\n", $x[1], c()); print $s;
my @x = (1, 2); sub c { @x = (); "c" } printf("%s-%s\n", $x[1] // "u", c());
my @x = (1, 2); sub c { shift @x; "c" } printf("%s-%s\n", $x[1] // "u", c());
my @x = (1, 2); sub c { shift @x; "c" } printf("%s-%s\n", $x[0], c());
my @x = (1, 2); sub c { unshift @x, 0; "c" } printf("%s-%s\n", $x[0], c());
my @x = (1, 2); sub c { @x = (7, 8); "c" } printf("%s-%s\n", $x[0], c());
my @x = (1, 2); sub c { $x[5] = 9; "c" } printf("%s-%s\n", $x[5] // "u", c());
my %h = (k => 1); sub c { delete $h{k}; "c" } printf("%s-%s\n", $h{k}, c());
my %h = (k => 1); sub c { %h = (k => 5); "c" } printf("%s-%s\n", $h{k}, c());
my $v = 1; my $r = \$v; sub c { $$r = 9; "c" } printf("%s-%s\n", $$r, c());
our $g = 1; sub c { $g = 9; "c" } printf("%s-%s\n", $g, c());
my @x = (1, 2); sub c { $x[1] = 9; "c" } printf STDOUT ("%s-%s\n", $x[1], c());
my @x = (1, 2); sub c { $x[1] = 9; "c" } printf("%s-%s\n", @x[1], c());
my @x = (1, 2); sub c { $x[1] = 9; "c" } sub g { print @_ } g(sprintf("%s-%s\n", $x[1], c()));
my @x = (1, 2); for my $i (0, 1) { printf("%s-%s\n", $x[$i], do { $x[$i] = 7; "d" }) }
my %h = (k => [1]); sub c { $h{k}[0] = 9; "c" } printf("%s-%s\n", $h{k}[0], c());
