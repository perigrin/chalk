# ABOUTME: A sub with a `return` inside each of two (or more) loops and a final return:
# ABOUTME: the exits share one function-exit Region. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Found compiling chalk's lib (Chalk::Grammar::Perl::TypeLibrary::join_types:
# two `for` loops, each with a `return`). B::SoN merges every exit into one
# Region feeding the Return; walking the second loop's body reached that
# Region and it was refused as "a loop body that ends neither going round
# nor leaving".
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{sub j { my ($l, $r) = @_; for my $x ($l, $r) { return "a$x" if $x eq 'U' } for my $y ($r, $l) { return "b$y" if $y eq 'V' } return 'X' } print j('U', 'b'), " ", j('V', 'b'), " ", j('a', 'b'), "\n";},
    q{sub j { my ($l, $r) = @_; for my $x ($l, $r) { return "a$x" if $x eq 'U' } for my $y ($r, $l) { return "b$y" if $y eq 'V' } for my $z ($l) { return "c$z" if $z eq 'W' } return 'X' } print j('U', 'b'), " ", j('V', 'b'), " ", j('W', 'b'), " ", j('a', 'b'), "\n";},
    q{sub j { my ($l, $r) = @_; for my $x ($l, $r) { return "a$x" if $x eq 'U' } my $i = 0; while ($i < 2) { return "b$i" if $i == 1 && $r eq 'V'; $i++ } return 'X' } print j('U', 'b'), " ", j('a', 'V'), " ", j('a', 'b'), "\n";},
    q{sub k { my ($v) = @_; return "k$v" } sub j { my ($l, $r) = @_; for my $x ($l, $r) { return k($x) if $x eq 'U' } for my $y ($r, $l) { return 7 if $y eq 'V' } return 'X' } print j('U', 'b'), " ", j('V', 'b'), " ", j('a', 'b'), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
