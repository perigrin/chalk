# ABOUTME: A foreach alias of a hash's value is the value's scalar (its cell), not the entry: a delete in the
# ABOUTME: body leaves it perl's value; an item freed before its turn stops by name, as perl's dies.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Audit 8 (trt001-trt005); producer docs/memory/chalks-hash-alias-is-the-entry.md.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}
for my $p (qw(ttrt001 ttrt002 ttrt003 ttrt004 ttrt005)) {
    my ( $v, $why ) = run_probe("t/data/audit-probes/$p.pl")->@*;
    is( $v, 'SAME', "perl's answer: probe $p" ) or diag $why;
}
for my $src (
    # the current item outlives a delete, a clear, a whole assign; a store reaches the hash while it is there
    q{my %x = (k => 1); for my $e (values %x) { delete $x{k}; $e = 3; print "$e ", $x{k} // "u", "\n" }},
    q{our %x = (k => 1); for my $e (values %x) { %x = (); print $e // "u", "\n" }},
    q{my %x = (k => 1); for my $e ($x{k}) { %x = (k => 5); print "$e $x{k}\n" }},
    q{my %x = (k => 1); for my $e ($x{k}) { $x{k} = 4; print "$e\n" }},
    q{my $r = {k => 1}; for my $e (values %$r) { delete $r->{k}; print $e // "u", "\n" }},
    q{my %x = (k => 1); for my $e ($x{j}) { delete $x{j}; print $e // "u", "|", exists $x{j} ? "e" : "n", "\n" }},
    q{my %x = (a => 1, b => 2); for my $e (values %x) { $e *= 10 } print join(",", map { "$_=$x{$_}" } sort keys %x), "\n";},
    # beside an array's elements: the list is made once, before the loop
    q{my %x = (k => 1); my @a = (7, 8); for my $e ($x{k}, @a) { delete $x{k}; print $e // "u", "\n" }},
    q{my %x = (k => 1); my @a = (7, 8); for my $e (@a, $x{k}) { print $e // "u", "\n"; $x{k} = 4 }},
    q{my %x = (k => 1); my @a = (7, 8); for my $e (values(%x), @a) { $e++; delete $x{k}; print $e // "u", "\n" } print "@a\n"},
    q{my %x = (k => 1); my @a = (7, 8); for my $e (values(%x), @a) { $a[1] = 5; push @a, 6 if @a < 3; print $e // "u", "\n" }},
    q{my %x = (k => 1); sub f { $_[0] .= "!" } for my $e (values %x) { f($e); print "$e $x{k}\n" }},
    # an item freed before its turn: perl dies ("Use of freed value in iteration"), chalk stops
    q{my %x = (a => 1, b => 2); for my $e (values %x) { delete @x{qw(a b)}; print "x\n" } print "end\n";},
    q{my %x = (a => 1, b => 2); for my $e ($x{a}, $x{b}) { delete $x{b}; print "x\n" } print "end\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# A HASH FLATTENED (its keys beside its values) whose body may delete stays refused by name
{
    my ( $v, $why ) = verdict(q{my %x = (k => 1); for my $e (%x) { delete $x{k}; print $e // "u", "\n" }})->@*;
    ok( $v eq q{REFUSED} && $why =~ /GAP: /, q{a hash flattened, its body deleting: refused by name} ) or diag "$v $why";
}
done_testing;
