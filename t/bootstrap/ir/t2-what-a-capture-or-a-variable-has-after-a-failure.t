# ABOUTME: `$1` where a match failed is that of the match before it, and an infinite constant is a number, not the word.
# ABOUTME: T2 stopped at the first; the second had the type of a text.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

same 'a capture after a match that failed' => <<'EOP';
sub a1($l) { 'k' =~ /(k)/ or die; if ( $l !~ /(y)/ ) { return $1 } return "m $1" }
sub a2($l) { 'kq' =~ /(k)(q)?/ or die; return $l =~ /(y)(z)?/ ? $2 // 'u' : $2 }
sub a3($l) { 'k' =~ /(k)/; if ( $l !~ /(y)/ ) { if ( $l !~ /(z)/ ) { return $1 } return "z $1" } return 0 }
sub a4($l) { 'k' =~ /(k)/; if ( $l !~ /(y)/ ) { { $l =~ /(z)/ } return $1 } return 0 }
sub a5($l) { my $r = ''; for my $x ('k', 'j') { $x =~ /(.)/; if ( $l !~ /(y)/ ) { $r .= $1 } } $r }
sub a6($l) { { 'k' =~ /(k)/; { 'i' =~ /(i)/ } if ( $l !~ /(y)/ ) { return $1 } } return 0 }
sub a7($l) { 'k' =~ /(k)/; $l =~ /(y)/ or return $1; return $1 }
sub a8($l) { 'k' =~ /(k)/; my $r = $l =~ /(y)/ ? 1 : a1('q') . $1; $r }
for my $l (qw(y z yz n)) { say join ' ', $l, a1($l), a2($l), a3($l), a4($l), a5($l), a6($l), a7($l), a8($l) }
EOP
same 'a number that is infinite, or none' => <<'EOP';
my $n = 9**9**9; my $s = 'Inf'; my $m = -9**9**9; my $q = 9**9**9 - 9**9**9;
say join ' ', $n, $s, $m, $q;
say $n + 1, ' ', $n - $n, ' ', $n == $s ? 'eq' : 'ne', ' ', $q == $q ? 'eq' : 'ne', ' ', $n > 1e308 ? 'big' : 'small';
$n++; say $n;
my @l = (9**9**9, 1, -9**9**9); say join ',', sort { $a <=> $b } @l;
say 1 / 9**9**9; say int(9**9**9); say 9**9**9 ? 't' : 'f'; my %h = (9**9**9 => 1); say keys %h;
say length(9**9**9), lc 9**9**9, 9**9**9 . 'x', -$q;
sub f($x = 9**9**9) { $x * 2 } say f(); say f(3);
EOP
same 'a reference in a list assignment' => <<'EOP';
my ($x, $y) = (1, [2, 3]); ($x, $y) = ($y, $x); say $x->[1], $y; push @$x, 4; say scalar @$x;
my ($h, $k) = ({a => 1}, 5); $h->{b} = 2; say join ',', sort keys %$h; say $k;
my @r; for my $i (1 .. 3) { my ($l, $n) = ([], $i); push @$l, $n; push @r, $l } say join ',', map { "@$_" } @r;
my ($p, $q) = ([1], [1]); say $p == $q ? 'same' : 'two'; my $z = $p; say $z == $p ? 'same' : 'two';
sub f ($c) { my ($u, $v) = $c ? ([1], 2) : (3, [4]); return ref($u) || $u } say f(1), f(0);
my ($aa, $bb) = ([]); say ref $aa, defined $bb ? 'd' : 'u';
sub g { my ($t, $o) = ({}, shift); $t->{$o}++; $o = $t; $t = undef; return join ',', %$o } say g('k'), g('j');
package O { sub DESTROY { print "gone\n" } } { my ($d, $e) = (bless({}, 'O'), {}); say 'in' } say 'out';
EOP
same 'what the new proofs are of' => <<'EOP';
use feature 'try'; no warnings;
sub c ($d) { my $x = 1; try { $x = [7]; die "no\n" if $d; $x = 'a' } catch ($e) { return $x->[0] . $e } return $x } print c(1), c(0), "\n";
sub e ($d) { my $x = 1; my $ok = eval { $x = [7]; die "no\n" if $d; $x = 'a'; 1 }; if (!$ok) { return $x->[0] } return "$x$ok" } say e(1), e(0);
my @t = (1); for my $n (@t) { push @t, [5] if @t < 3; say ref $n ? $n->[0] : $n + 1 }
my @b = (undef, 5, [6]); my $old = \$b[0]; $b[0] //= shift @b; say $b[0] + 1, $b[1][0], scalar @b, defined $$old ? 'd' : 'u';
my $q = [3]; my $r = $q; bless $q, $ARGV[0] // 'K'; say ref $r, $r->[0];
EOP

done_testing;
