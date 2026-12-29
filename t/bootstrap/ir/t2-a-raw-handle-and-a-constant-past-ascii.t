# ABOUTME: A file opened `<:raw` or `>:raw`, and a program with a string past ASCII: lc, hex, reverse and chop of another
# ABOUTME: string are perl's.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class'; no warnings; $src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my $p = "/tmp/t2-raw-$$"; open(my $o, ">:raw", $p) or die "no\n"; print $o "ab\ncd\n"; close $o; open my $fh, "<:raw", $p or die "no\n"; my $s = do { local $/; readline $fh }; close $fh; print length($s), $s; open($fh, "<:raw", "/nonesuch") or print "none\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my $u = "\x{e9}"; sub f ($s) { return lc($s) . hex("ff") . oct("0x1F") . ucfirst(lc $s) . reverse($s) } my $x = "AbC"; chop(my $y = $x); print f($x), $y, length($u), "\n";
},
    q{my $u = "\x{e9}a"; sub f ($s) { return scalar reverse $s } print length f($u), ord f($u)},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

use Chalk::CodeGen::Harness::AuditProbe ();
for my $src (q{my $u = "\x{e9}"; sub f ($s) { return hex $s } print f($u . "1")}, q{my $u = "\x{e9}"; sub f ($s) { return lc $s } print length f($u)} ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file(".pl");
    print $fh "use v5.42; no warnings; $src;\n"; close $fh;
    is Chalk::CodeGen::Harness::AuditProbe::run_probe($pl)->[0], "LOUD", "stopped where it meets one: $src";
}

done_testing;
