# ABOUTME: An array flattened into push's list or a foreach's list beside a later call that grows it holds the
# ABOUTME: elements it had when flattened: perl's answer. B::SoN -> chalk -> lli.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R7: `push @t, @$r, c()` with c pushing onto @$r gave
# `1 2 9 c` for perl's `1 2 c`: the array was read after the call ran.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t; unshift @t, @$r, c(); print "@t\n";},
    # (perl's list holds the elements by alias: a store through it, or a shift
    # that frees one -- perl then reads the freed scalar -- refused)
    q{my $r = [1, 2]; sub c { push @$r, 9; "c" } for my $e (@$r, c()) { $e = 0 } print "@$r\n";},
    q{my $r = [1, 2]; sub c { shift @$r; "c" } for my $e (@$r, c()) { print "$e," } print "\n";},
    q{my @x = (1, 2); sub g { push @x, 9; 3 } my @o; push @o, @x, g(); print "@o|@x\n";},
    q{my @x = (1, 2); for my $e (@x, push(@x, 9)) { print "$e," } print "@x\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}
for my $src (
    q{my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t; push @t, @$r, c(); print "@t\n";},          # tra464
    q{my $r = [1, 2]; sub c { push @$r, 9; "c" } for my $e (@$r, c()) { print "$e," } print "\n";},  # tra485
    q{our @a = (1, 2); sub c { push @a, 9; "c" } my @t; push @t, @a, c(); print "@t\n";},
    q{my $r = [1, 2]; my @t; push @t, @$r, 3; print "@t\n";},
    q{my @a = (1, 2); for my $e (@a, 3) { print "$e," } print "\n";},
    # (a `my` array the walk holds as its literal: flattened into its elements
    # where it stands, a copy already -- te0276)
    q{my @x = (1, 2); my @o; push @o, @x, (push(@x, 9)); print join(",", map { $_ // "u" } @o), "\n";},
    q{my @x = (1, 2); my @o; unshift @o, @x, (push(@x, 9)); print "@o|@x\n";},
    q{my @x = (1, 2); my @o; push @o, @x, (shift(@x)); print "@o|@x\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
