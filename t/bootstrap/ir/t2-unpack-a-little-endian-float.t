# ABOUTME: unpack of one little-endian float (`d<`, `f<`) reads its string's first 8 or 4 bytes as
# ABOUTME: perl does, its one value scalar or list alike; a string too short is a stop, never a wrong answer.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/Sereal/Decoder.pm, a FLOAT or DOUBLE:
# `return unpack( 'd<', $self->bytes(8) ) if $tag == 0x23`).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(<<'EOP');
my $s = "\0\0\0\0\0\0\xf8\x3f"; my $x = unpack("d<", $s); print $x + 1, "\n";
my $f = "\0\0\xc0\x3f"; print scalar unpack("f<", $f), "\n";
sub g { return unpack("d<", $_[0]) }
my $v = g("\x9a\x99\x99\x99\x99\x99\xb9\xbf"); print "$v\n";
my @l = g($s); print scalar(@l), " $l[0]\n";
EOP
is $r->{verdict}, 'SAME', 'a double and a float, scalar and as a sub\'s list' or diag $r->{why} // explain $r;

# NEVER WRONG: too short a string is perl's undef in scalar context, an
# empty list in a list -- T2 stops.
$r = tap(q{my $x = unpack("d<", "\0\0\0"); print defined $x ? "d\n" : "u\n";});
ok( $r->{verdict} eq 'REFUSED' || ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)/, 'a string too short: refused or stopped, loudly' ) or diag explain $r;

done_testing;
