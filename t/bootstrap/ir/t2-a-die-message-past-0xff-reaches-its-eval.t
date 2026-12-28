# ABOUTME: A die whose message holds a character past 0xFF gives $@ (or a catch) perl's string, its site added
# ABOUTME: where perl adds it; uncaught, a loud stop (found compiling T2 with itself: a refusal naming its pattern).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


my sub tap ($code) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh 'use v5.42; my $n = 0xFDD0; sub f ($m) { die "a" . chr($n) . $m } sub say_it ($e) { print index( $e, " at " ), ":", index( $e, "\n" ) > 0 ? "nl" : "", ":", ord( substr $e, 1, 1 ), $e =~ / at .* line 1\.\n\z/ ? "site" : "", "\n" } ' . "$code\n";
    close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $case (
    [ 'from a sub',               q{eval { f("\n"); 1 } or say_it($@);} ],
    [ 'its site added',           q{eval { f(""); 1 } or say_it($@);} ],
    [ 'in the eval itself',       q{eval { die "a" . chr($n) . "b\n" }; say_it($@);} ],
    [ 'of a list',                q{eval { die "\xE9", chr($n), "\xE9", "\n" }; say_it($@);} ],
    [ 'of a list, its site added', q{eval { die "\xE9", chr($n) }; say_it($@);} ],
    [ 'died again',               q{eval { eval { f("x\n") }; die $@ if $@ =~ /x/; 1 } or say_it($@);} ],
    [ 'caught',                   q{try { f("t\n") } catch ($e) { say_it($e) }} ],
    [ 'a byte string past ASCII', q{eval { my $b = "\xE9\xE8"; die $b . "\n" }; say_it($@);} ],
    [ 'uncaught, its characters bytes', q{my $w = "\xE9" . chr($n); print "x\n"; die substr( $w, 0, 1 ), "\n";} ],
) {
    my ( $name, $code ) = @$case;
    my $r = tap($code);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

# NEVER WRONG: what perl writes with a warning.
my $r = tap(q{print "x\n"; f("\n");});
ok( $r->{verdict} eq 'SAME' || ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)/, 'uncaught: loud' ) or diag explain $r;

done_testing;
