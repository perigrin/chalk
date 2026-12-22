# ABOUTME: ord and chr where a string constant goes past ASCII (each character at most 0xFF:
# ABOUTME: one byte in T2, chr past 0xFF a stop) are perl's.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/Sereal/Decoder.pm: `"=\xF3rl"`, then
# `ord $self->bytes(1)`).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(q{my $s = "=\xF3rl"; print ord(substr($s, 1, 1)), " ", ord($s), " ", length(chr(243) . "x"), " ", chr(0xF3) eq substr($s, 1, 1) ? "eq" : "ne", "\n";});
is $r->{verdict}, 'SAME', 'ord and chr of a byte past ASCII' or diag $r->{why} // explain $r;

# NEVER WRONG: a character past 0xFF is no byte.
$r = tap(q{my $s = "=\xF3rl"; my $c = chr(300 + length $s); print ord($c), "\n";});
ok( $r->{verdict} eq 'REFUSED' || ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)/, 'chr past 0xFF: refused or stopped, loudly' ) or diag explain $r;

done_testing;
