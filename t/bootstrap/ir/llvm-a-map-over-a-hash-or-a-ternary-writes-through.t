# ABOUTME: A map or grep over a hash, or over a ?: of an array, aliases the hash's values and the array's elements:
# ABOUTME: a store through $_ reaches them. Perl's answer. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R4: `map { $_ *= 2 } %h` left %h as it was (perl
# doubles each value), and so did `map { $_ *= 2 } $c ? @a : ()` for @a.
# A map over a hash also counted its keys, not its keys and values. And
# `$_ .= "!" for (($x += 1) *= 2)` left $x at 4 for perl's `4!`.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my %h = (a => 1); my @m = map { $_ *= 2 } %h; print join(",", %h), "\n";},                          # trs073
    q{my %h = (a => 1); my @m = grep { $_++ } %h; print join(",", %h), "\n";},                            # trs074
    q{our %h = (a => 1); my @m = map { $_ *= 2 } %h; print join(",", %h), "\n";},                         # trs080
    q{my $h = {a => 1}; my @m = map { $_ *= 2 } %$h; print join(",", %$h), "\n";},                        # trs081
    q{my @a = (1, 2, 3); my $c = 1; my @m = map { $_ *= 2 } $c ? @a : (); print "@a\n";},                # trs082
    q{my @a = (1, 2, 3); my @m = grep { $_++ } @a ? @a : (); print "@a\n";},                             # trs091
    q{my @a = (1, 2, 3); my @m = map { $_ *= 2 } (@a ? @a : ()); print "@a\n";},                         # trs092
    q{my %h = (a => 1, b => 2); my @m = map { $_ *= 2 } %h; print join(",", map { "$_=$h{$_}" } sort keys %h), "|", scalar(@m), "\n";},
    q{my %h = (a => 1, b => 2); my @m = map { "<$_>" } %h; print scalar(@m), "\n";},
    q{our %h = (a => 1, b => 2); print join(",", sort map { $_ } %h), "\n";},
    q{my %h = (a => 1); my $n = grep { $_ } %h; print "$n\n";},
    # (an assignment to an assignment: perl's alias is the variable both store -- trb764)
    q{my $x = 1; $_ .= "!" for (($x += 1) *= 2); print "$x\n";},
    q{my $x = 1; for my $e (($x += 1) *= 2) { $e .= "!" } print "$x\n";},
    q{my $x = 1; my @m = map { $_ .= "!" } (($x += 1) *= 2); print "$x @m\n";},
    q{our $x = 1; for my $e (($x += 1) *= 2) { $e .= "!" } print "$x\n";},
    q{my @a = (1); for my $e (($a[0] += 1) *= 2) { $e .= "!" } print "@a\n";},
    q{my $x = 1; for my $e ((($x += 1) *= 2) -= 1) { $e .= "!" } print "$x\n";},
    q{my $x = 1; for my $e (($x = 2) += 1) { $e .= "!" } print "$x\n";},
    q{my $x = 1; sub g { $_[0] .= "!" } g(($x += 1) *= 2); print "$x\n";},
    # (a ?: of REFERENCES an element is stored through is not a list of aliases -- xxk12, f8 merge)
    q{my (@a,@b); for my $c (0,1,1) { my $t = $c ? \@a : \@b; push @$t, $c; $t->[0] .= "x" } print "@a|@b\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# (a ?: of hashes, or a foreach over a hash its body stores: perl's answer or a refusal by name)
for my $src (
    q{my %h = (a => 1); my $c = 1; my @m = map { $_ *= 2 } $c ? %h : (); print join(",", %h), "\n";},
    q{my %h = (a => 1, b => 2); for my $e (%h) { $e .= "!" } print join(",", map { "$_=$h{$_}" } sort keys %h), "\n";},
    q{my $x = 1; for my $e (($x = 3) .= "a") { $e .= "!" } print "$x\n";},
    q{my $x = 1; my $r = \$x; for my $e (($$r += 1) *= 2) { $e .= "!" } print "$x\n";},
    q{my $x = "x"; for my $e (($x .= "a") .= "b") { $e .= "!" } print "$x\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}

done_testing;
