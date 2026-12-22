# ABOUTME: length of a qx's bytes, or of a string constant's characters below 0x100, is perl's count --
# ABOUTME: T2 holds each as one byte, where a string constant goes past ASCII.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t/bootstrap/ir/wire-reads-frees-what-it-checks.t:
# `push @wires, $json if length $json`, $json a qx's).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    binmode $fh, ':utf8';
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(q{use v5.36; use utf8; my $s = "é"; my $j = qx(printf "ab\\303\\251"); print length($j), "|", length qx(printf "xyz"), "\n"; print "ok\n" if $s ne "";});
is $r->{verdict}, 'SAME', 'a qx of bytes past ASCII, beside a constant past ASCII' or diag $r->{why} // explain $r;
# (a constant's characters below 0x100 are T2's bytes, one each: Chalk::Sereal::Decoder's "=\xF3rl")
$r = tap(q{use v5.36; use utf8; my $s = "é"; my $m = "=\xF3rl"; print length($s), "|", length($m), "|", length($m . "x"), "\n";});
is $r->{verdict}, 'SAME', 'a length of constants past ASCII, below 0x100' or diag $r->{why} // explain $r;

done_testing;
