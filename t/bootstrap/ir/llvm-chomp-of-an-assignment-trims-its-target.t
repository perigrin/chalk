# ABOUTME: `chomp(my $e = $@)` trims $e, the assignment's target, not its source.
# ABOUTME: Perl's answer or a refusal by name. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R22: `eval { die "ab\n" }; chomp(my $e = $@)` printed
# `<ab\n>` for perl's `<ab>`: the wire chomped $@ (EntryWrite to $@) and $e
# was the unchomped read. The sassign pushed its source, not its target.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{eval { die "ab\n" }; chomp(my $e = $@); print "<$e>\n";},                                 # trs352
    q{eval { die "ab\n" }; my $n = chomp(my $e = $@); print "<$e>$n\n";},                       # trs363
    q{our $g = "ab\n"; chomp(my $e = $g); print "<$e><$g>\n";},                                  # trs357
    q{my $g = "ab\n"; chomp(my $e = $g); print "<$e><$g>\n";},
    q{my $g = "ab"; chop(my $e = $g); print "<$e><$g>\n";},
    q{my $e; my $g = "ab\n"; chomp($e = $g); print "<$e><$g>\n";},
    q{our $e; my $g = "ab\n"; chomp($e = $g); print "<$e><$g>\n";},
    q{my $g = "ab\n"; my $e; sub c { $e } chomp($e = $g); print "<", c(), "><$g>\n";},
    q{my $g = "ab\n"; my $e; my $r = \$e; chomp($e = $g); print "<$$r><$g>\n";},
    q{my $g = "ab\n"; for my $i (1, 2) { chomp(my $e = $g); print "<$e>" } print "<$g>\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}
# (the plain spelling: perl's answer)
is( verdict(q{eval { die "ab\n" }; my $e = $@; chomp $e; print "<$e>\n";})->[0], 'SAME', 'my $e = $@; chomp $e' );

done_testing;
