# ABOUTME: pack 'Q' of one value writes its unsigned 64 bits, and unpack 'q' reads 8 bytes as one signed
# ABOUTME: integer, scalar or list alike, as perl does; a string too short is a stop, never a wrong answer.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(<<'EOP');
use v5.42;
sub q8 ($d) { return pack 'Q', $d }
sub both ($d) { return '' . unpack 'q', pack 'Q', $d }
print join( ",", map { both($_) } "18446744073709551615", "9223372036854775808", "7" ), "\n";
print length( q8(3) ), "|", join( ",", map { ord } split //, q8(258) ), "|", q8(-1) eq "\xff" x 8 ? "same" : "not", "\n";
my $x = unpack 'q', "abcdefghij"; my @l = unpack 'q', "\0\0\0\0\0\0\0\1"; print "$x ", scalar(@l), " $l[0]\n";
print unpack( 'd<', pack( 'Q', 4607182418800017408 ) ), "\n";
EOP
is $r->{verdict}, 'SAME', 'one integer packed and unpacked' or diag $r->{why} // explain $r;

# NEVER WRONG: too short a string is perl's undef or an empty list -- T2 stops.
$r = tap(q{my $x = unpack("q", "\0\0\0"); print defined $x ? "d\n" : "u\n";});
ok( $r->{verdict} eq 'REFUSED' || ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)/, 'a string too short: refused or stopped, loudly' ) or diag explain $r;

done_testing;
