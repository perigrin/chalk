# ABOUTME: A string constant with a character past 0xFF is a string tagged utf8: carried, tested and encoded as perl
# ABOUTME: does; an op that takes bytes only stops at it by name, and only where the program reaches it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff    ();
use Chalk::CodeGen::Harness::AuditProbe ();

my sub program ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; $src\n"; close $fh;
    return $pl;
}

for my $src (
    'sub f ($x) { die "no \x{2014} $x\n" if $x > 5; return $x } print f(3), "\n";',
    'my $s = "a \x{2014} \x{e9}b"; utf8::encode($s); print length($s), $s, "\n";',
    'my $s = @ARGV ? "b" : "\x{2014}"; my @l = ( 1, $s ); my $t = $l[1]; utf8::encode($t); print $s ? "t" : "f", defined $s ? "d" : "u", $t, "\n";',
) { my $r = Chalk::CodeGen::Harness::TapDiff->compare( program($src) ); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

for my $src (
    'my $s = "\x{2014}"; print length($s), "\n";',
    'my $s = "\x{2014}"; $s .= "a"; utf8::encode($s); print $s, "\n";',
    'my %h = ( "\x{2014}" => 1 ); print scalar( keys %h ), "\n";',
) { like Chalk::CodeGen::Harness::AuditProbe::run_probe( program($src) )->[0], qr/\A(?:LOUD|REFUSED|SAME)\z/, "never a wrong answer: $src"; }

done_testing;
