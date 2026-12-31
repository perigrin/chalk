# ABOUTME: Whole straight-line programs through the builder being written (Order, Repr, Lowering,
# ABOUTME: Assembler) and lli: perl's stdout and exit status, or a refusal by name.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::CodeGen::Harness::LLI;
use Chalk::Test::NewPath;

my $path = Chalk::Test::NewPath->new;
plan skip_all => 'perl5-son not found at ' . $path->son . ' (set PERL5_SON_LIB)' unless -f $path->son . '/B/SoN.pm';
plan skip_all => 'no lli' unless Chalk::CodeGen::Harness::LLI->lli;

my $by_zero = q{my $z = 0; print "before\n"; print 1 / $z; print "after\n";};
for my $source (
    q{my $x = 7; my $y = 2; print $x + $y, "\n", $x - $y, "\n", $x * $y, "\n", $x / $y, "\n", $x % $y, "\n", -$x % $y, "\n";},
    q{my $x = 7; my $y = 2; print $x < $y, "|", $x >= $y, "|", $x == $y, "|", $x != $y, "|", $x <=> $y, "|", !$x, "\n";},
    q{my $s = "abc"; my $t = "abd"; print $s lt $t, "|", $s eq $t, "|", $s cmp $t, "|", $s ge $t, "\n";},
    q{my $x = 9223372036854775807; print $x + 1, "\n", $x - 1, "\n", $x == 9223372036854775806, "\n", 18446744073709551615 - 1, "\n";},
    q{no warnings; my $n = "nan"; my $m = $n + 0; print $m == $m, "|", $m != $m, "|", $m <=> 1, "|\n";},
    q{my $r = print "x"; print $r, "\n"; print 1 == 1, "\n";},
    q{no warnings; my $s = "12abc"; my $e = "1e3"; print $s + 1, "\n", $e * 2, "\n";},
    $by_zero,
    q{my $z = 0; print "before\n"; print 1 % $z; print "after\n";},
    q{my $z = 0; my $q = 1 / $z; print "before\n"; print $q;},
    q{print "\xe9\n", 1e15, "|", 0.1 + 0.2, "|", 7.5 % 2, "|", -7.9 % 3, "|", -9223372036854775807 - 1, "\n";},
) {
    my ( $want, $got ) = ( $path->perl($source), eval { $path->run($source) } );
    is $got->{out},  $want->{out},  "stdout: $source" or diag $@ || $got->{err};
    is $got->{exit}, $want->{exit}, '... and exit status';
}
like $path->run($by_zero)->{err}, qr/\AIllegal division by zero at .* line \d+\.\n/, "perl's message, on stderr";

my $REFUSED = 'T2: out of its slices \(';
like dies { $path->text('print qr/x/;') }, qr/$REFUSED/, 'a regex is refused';
like dies { $path->text('my $r = \1; print $r > 5;') }, qr/$REFUSED/, 'a reference is refused';

# WHAT A CONVERSION MAKES IS GIVEN UP after its last use (Ownership's).
my ($program) = $path->text('no warnings; my $s = "12abc"; print $s + 1;') =~ /^(define internal i32 \@program\(.*?^\})/ms;
like $program, qr/^  call void \@t2_drop\w*\(/m, 'a made string is dropped';

# THE SAME TEXT IN EVERY PROCESS. (No division: its message holds the temporary file's name.)
my @texts = map {
    scalar qx(PERL_HASH_SEED=$_ $^X -Ilib -It/lib -MChalk::Test::NewPath -e 'print Chalk::Test::NewPath->new->text(q{my \$x = 7; my \$s = "ab"; print \$x + 1, \$x < 2, \$s lt "b", !\$x, "cd", -\$x;})')
} 1, 2;
ok length $texts[0], 'a text';
ok $texts[0] eq $texts[1], '... byte for byte the same with another hash seed';

done_testing;
