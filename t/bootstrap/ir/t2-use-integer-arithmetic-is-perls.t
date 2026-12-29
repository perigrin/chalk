# ABOUTME: arithmetic, negation, comparison and bitwise ops under `use integer` through T2 answer as perl:
# ABOUTME: operands truncated to IVs, results wrapped, / toward zero, % and >> with the left side's sign.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub same ($name, $src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh $src; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

# One program for each kind of operand: what T2 types (an i64, a double, a
# string constant) and what it keeps in a %Slot.
my @v = ( '7', '-7', '5.9', '-5.9', '9223372036854775807', '(-9223372036854775807 - 1)', '18446744073709551615', '1e30', '"12abc"', '"-3.7"' );
my @e = ( map( { my $op = $_; map { "\$x $op $_" } '2', '-2.9', '$x' } qw(+ - *) ),
    map( { my $op = $_; map { "\$x $op $_" } '2', '-2.9', '-1' } qw(/ %) ),
    '-$x', map( { "(\$x $_ 5.1) + 0" } qw(< <= > >= == != <=>) ) );
my %in = ( typed => sub ($v) { $v }, slot => sub ($v) { "\$ENV{CHALK_NO_SUCH} // $v" } );
for my $kind ( sort keys %in ) {
    for my $v (@v) {
        same( "$kind $v", "no warnings;\nmy \$x = " . $in{$kind}->($v) . ";\nuse integer;\n"
            . join '', map { "print '$_: ', $_, \"\\n\";\n" } @e );
    }
}

# A BITWISE OP under it is signed, and >> keeps the sign.
my @b = ( map( { my $op = $_; map { "\$x $op $_" } "-1", "5", "-2.9" } qw(& | ^) ), "~\$x", "~~\$x",
    map( { my $op = $_; map { "\$x $op $_" } 0, 1, 63, 64, 200, -1, -64 } qw(<< >>) ), "(\$x >> 1) + 1", "(\$x & -8) >> 2", "(\$x | 1) < 0 ? 1 : 0" );
for my $kind ( sort keys %in ) {
    for my $v (@v) {
        same( "bitwise, $kind $v", "use feature 'bitwise'; no warnings;\nmy \$x = " . $in{$kind}->($v) . ";\nuse integer;\n"
            . join '', map { "print '$_: ', $_, \"\\n\";\n" } @b );
    }
}
same( 'a string bitwise op is itself', q{use feature "bitwise"; use integer; my $s = $ENV{CHALK_NO_SUCH} // "ab"; print $s |. "  ", "\n";} );
same( 'the dual op on two strings is the string one', q{use integer; my %h = (a => "ab", b => "  "); my $s = $h{a}; my $t = $h{b}; my $r = $s | $t; print "$r\n";} );
same( 'only the bitwise ops in its scope', q{my $x = $ENV{CHALK_NO_SUCH} // -8; print $x >> 1, " ", do { use integer; $x >> 1 }, " ", ~0, "\n";} );
same( 'a bitwise op= and a loop', q{use integer; my $t = $ENV{CHALK_NO_SUCH} // -1000; for my $i (1 .. 3) { $t >>= 1; $t ^= $i } print "$t\n";} );

same( '-"abc" is a string', q{use integer; my $s = $ENV{CHALK_NO_SUCH} // "abc"; print -$s, "\n";} );
same( 'a zero divisor', q{use integer; my $x = $ENV{CHALK_NO_SUCH} // 7; print eval { $x / 0.5 } // $@; print eval { $x % 0.5 } // $@;} );
same( 'only what is in its scope', q{my $x = $ENV{CHALK_NO_SUCH} // 7; print $x / 2, " ", do { use integer; $x / 2 }, "\n";} );
same( 'op= and a loop', q{use integer; my $t = 0.5; for my $i (1 .. 4) { $t += $i * 1.9; $t /= 2 } my %h = (k => 7.7); $h{k} -= 0.9; print "$t $h{k}\n";} );
same( 'a wrap round a loop', q{use integer; my $t = 1; $t *= 3 for 1 .. 50; print "$t\n"; my $n = 0; for (my $i = 0; $i < 5.9; $i += 1.9) { $n++ } print "$n\n";} );
same( 'Chalk::IR::Analysis::Ranges::_iv_div', q{sub _iv_div ( $a, $k ) { use integer; return $a / $k; } print _iv_div( -9, 4 ), " ", _iv_div( 9223372036854775807, 3 ), "\n";} =~ s/^/use v5.42;\n/r );

done_testing;
