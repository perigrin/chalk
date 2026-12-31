# ABOUTME: Strings and steps through the LLVM builder that is being written: `.`, `x`, length, ++, **, and
# ABOUTME: the comparisons of strings and `!`, each program's output and exit status against perl's.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::CodeGen::Harness::LLI;
use Chalk::Test::NewPath;

my $path = Chalk::Test::NewPath->new;
plan skip_all => 'perl5-son not found at ' . $path->son . ' (set PERL5_SON_LIB)' unless -f $path->son . '/B/SoN.pm';
plan skip_all => 'no lli' unless Chalk::CodeGen::Harness::LLI->lli;

# (every operand is a variable: B::SoN works out an operation on constants itself)
my $each = sub ( $code, @values ) { 'no warnings; ' . join ' ', map { "{ my \$x = $_; $code print qq{\\n}; }" } @values };
my @programs = (
    # Comparisons.
    ( map { "my \$x = $_->[0]; my \$y = $_->[1]; " . join ' ', map { "print \$x $_ \$y, '|';" } qw(eq ne lt gt le ge cmp) }
            [ '"a"', '"b"' ], [ '"10"', '"9"' ], [ '""', '"0"' ], [ '"\x{e9}"', '"\x{263a}"' ] ),
    # Joined, repeated.
    q{no warnings; my $s = "ab"; my $n = 7; my $h = 0.5; my $u; print $s . $n, $n . $h, $s . $u . "|", $n . $n + 1, ( $n == 7 ) . $s, "\n";},
    q{no warnings; my $s = "ab"; my $k = 3; my $m = -1; my $t = "3abc"; my $z = 7; print $s x $k, "|", $s x $m, "|", $s x $t, "|", $z x $k, "|", $z x 0.9, "\n";},
    q{my $s = "a"; $s .= "b"; my $t = $s; $s .= $t; $s = $s . $s; print $s, $t;},
    q{my $c = 1; my $s = "a"; if ($c) { $s .= "b" } else { $s = $s x 3 } print $s . $s;},
    # Length.
    $each->( 'print defined( length $x ) ? length $x : "undef";', 'undef', '""', '"abc"', '"\x{263a}b"', '"\x{e9}"', '12345', '0.5' ),
    # Characters past 0xFF joined to bytes.
    q{my $b = "\xe9"; my $w = "\x{263a}"; my $j = $b . $w; print length $j, $j eq "\xe9\x{263a}" ? "same" : "not", $j lt $w ? "less" : "not", length( $j x 3 ), "\n";},
    q{my $b = "\xe9"; my $w = "\x{263a}"; my $c = $b eq "\xe9" ? $b : $w; print length( $c . $w ), $c;},
    # Steps.
    $each->( '$x++; print $x; my $was = $x++; print "|", $was, "|", $x;', '"az"', '"Zz"', '"a9"', '"zz"', '""', 'undef', '9223372036854775807', '1.5', '"12"', '"3x"' ),
    $each->( '$x--; print $x;', '"az"', '5', '0.5', 'undef', '"-3"' ),
    # Powers.
    $each->( 'my $h = 0.5; my $t = 3; my $e = 62; my $m = -1; print $x ** $h, "|", $x ** $t, "|", $x ** $e, "|", $x ** $m;', 2, -8, '"3"', '1.5' ),
    # Not.
    $each->( 'print "[", !$x, !!$x, "]";', '""', 0, '"0.0"', 'undef', '"a"', '0.0' ),
);
for my $source (@programs) {
    my ( $want, $got ) = ( $path->perl($source), eval { $path->run($source) } );
    is $got->{out},  $want->{out},  "stdout: $source" or diag $@ || $got->{err};
    is $got->{exit}, $want->{exit}, '... and exit status';
}

done_testing;
