# ABOUTME: A `my @c = ($arg)` in a sub, first used in a loop body after it: made before the
# ABOUTME: loop, once, as its statement runs. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Found compiling chalk's t/ (Chalk::Grammar::Perl::TypeLibrary::_ancestors:
# `my @chain = ($type); while (...) { push @chain, $next }`). An argument is
# made at the sub's entry, so the array of it is made as the loop is entered;
# it was refused as "an array first made in an arm or a loop body".
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{sub anc { my ($t) = @_; my @c = ($t); my $i = 0; while ($i < 2) { push @c, $i; $i++ } return @c } print join(",", anc('a')), " ", scalar(my @x = anc('b')), "\n";},
    q{use v5.42; sub anc ($t) { my @c = ($t); my $i = 0; while ($i < 2) { push @c, $i; $i++ } return scalar(@c) } print anc('a'), "\n";},
    q{my %P = (a => 'b', b => 'c'); sub anc { my ($t) = @_; my @c = ($t); my $u = $t; while (my $n = $P{$u}) { push @c, $n; $u = $n } push @c, 'U' unless $c[-1] eq 'U'; return @c } print join(",", anc('a')), "\n";},
    q{sub f { my ($t, $k) = @_; my @c = ($t, $k); for my $i (1 .. 2) { push @c, $i } "@c" } print f('x', 'y'), "|", f('p', 'q'), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
