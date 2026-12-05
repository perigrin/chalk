# ABOUTME: `\substr(...)` and `\(substr(...) = ...)` are perl's LVALUE reference: ref says LVALUE, a
# ABOUTME: read through it is the substring now; a write through it is refused at run time, by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Audit 8, R18 (trb812); producer docs/research/2026-12-05-an-lvalue-reference.md.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}
for my $src (
    q{my $x = 1; my $y = 5; my $rf = \((substr($x, 0, 1) = "z")); print ref($rf), "|$x $y\n";},
    q{my $s = "abc"; my $r = \substr($s, 1, 1); print ref($r), $$r, "\n"; $s = "xyz"; print $$r, "\n";},
    q{our $g = "abcd"; my $r = \substr($g, 1); print ref($r), " ", $$r, "\n";},
    q{my $x = "hello"; my $r = \((substr($x, 1, 3) = "EY")); print $$r, " $x ", ( $r ? "t" : "f" ), "\n";},
    q{use Scalar::Util qw(reftype); my $s = "abc"; my $r = \substr($s, 0, 2); print reftype($r), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# A WRITE THROUGH IT is perl's substr replacement on the variable (mg.c
# magic_setsubstr): its length becomes the value's unless it was left open
# or negative; a negative offset moves by the change. Outside the string it
# dies, as perl's.
for my $src (
    q{my $s = "abc"; my $r = \substr($s, 1, 1); $$r = "QQ"; print "$s|$$r\n";},
    q{my $s = "abc"; my $r = \substr($s, 1, 1); $$r = "QQ"; $$r = "z"; print "$s|$$r\n";},
    q{my $t = "hello"; my $q = \substr($t, -2); $$q = "XY Z"; print "$t|$$q\n";},
    q{my $t = "hello"; my $q = \substr($t, -3, 2); $$q = "abc"; print "$t|$$q\n"; $$q = ""; print "$t|$$q\n";},
    q{my $u = "abcdef"; my $w = \substr($u, 1, 2); $u = "012345"; $$w = "__"; print "$u\n";},
    q{my $v = "ab"; my $x = \substr($v, 1); $v = ""; eval { $$x = "k"; 1 } or print "died: $@"; print "[$v]\n";},
    q{our $g = "abc"; my $r = \substr($g, 0, 1); $$r = "Z"; print "$g\n";},
    q{my $s = "abc"; my $r = \substr($s, 1, 1); sub w { ${$_[0]} = "-" } w($r); print "$s\n";},
    q{my $x = "hello"; my $r = \((substr($x, 1, 3) = "EY")); $$r = "ipp"; print "$x $$r\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "a write through it, perl's answer: $src" ) or diag $why;
}
# ITS VARIABLE IS A PLACE: each pass's own `my`, a captured one, one that
# outlives its sub's call.
for my $src (
    q{my @r; for my $i (1..2) { my $s = "ab$i"; push @r, \substr($s, 1); } print join(",", map { $$_ } @r), "\n";},
    q{my $s = "abc"; my $f = sub { $s = "xyz" }; my $r = \substr($s, 1, 1); $f->(); print $$r, "\n";},
    q{sub f { my $s = shift; return \substr($s, 1, 1) } my $r = f("abc"); my $q = f("xyz"); print $$r, $$q, "\n"; $$r = "B"; print $$r, $$q, "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "its variable a place, perl's answer: $src" ) or diag $why;
}
done_testing;
