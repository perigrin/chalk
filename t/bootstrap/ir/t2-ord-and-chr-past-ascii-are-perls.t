# ABOUTME: ord and chr where a string constant goes past ASCII (each character at most 0xFF:
# ABOUTME: one byte in T2), and where chr makes a character past 0xFF, are perl's.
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

# PAST 0xFF IT IS THE CHARACTER (the utf8 spec): of 2, 3 and 4 bytes, each
# end of each; joined, counted, compared, found, a hash's key and matched.
$r = tap(q{for my $n ( 255, 256, 304, 0x7FF, 0x800, 0xFDD0, 0xFFFD, 0x10000, 0x1F600, 0x10FFFF ) { my $c = chr $n; my $s = "a${c}b\xE9$c"; print join( " ", ord($c), length($c), length($s), ord( substr $s, 1, 1 ), index( $s, $c, 2 ), $c eq chr($n) ? "eq" : "ne", { $c => 7 }->{ chr $n }, join ",", map { ord } split //, $s ), "\n" }});
is $r->{verdict}, 'SAME', 'chr past 0xFF' or diag $r->{why} // explain $r;

# (T2's own _pattern_parts: a placeholder character per run-time part)
$r = tap(q{use v5.42; our $L = 0xFDD0; my @l; sub p ($n) { return "x" if $n < 1; push @l, $n; return chr( $L + $#l ) . p( $n - 1 ) } my $s = p(3); print length $s, " ", join( ",", map { ord($_) >= $L && ord($_) < $L + 32 ? "l" . ( ord($_) - $L ) : $_ } split //, $s ), "\n";});
is $r->{verdict}, 'SAME', 'chr of a placeholder' or diag $r->{why} // explain $r;

# NEVER WRONG: what is no character of UTF-8.
$r = tap(q{my $n = $ENV{X} // 0xD800; print length chr($n), "\n";});
ok( $r->{verdict} eq 'REFUSED' || ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)/, 'chr of a surrogate: refused or stopped, loudly' ) or diag explain $r;

done_testing;
