# ABOUTME: `EXPR while COND` and `do {...} while COND` after a next, in an if and in a loop's body: the condition
# ABOUTME: runs once a turn, and what follows the loop runs. Both went wrong without a word.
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

same 'EXPR while COND, after a next and in an if' => <<'EOP';
my %n = (a => "b", b => "c"); my @q;
sub f { return shift @q }
for my $k (1, 2) { next if @ARGV; my $u = "a"; my @a; push @a, $u while $u = $n{$u}; say "@a" }
if (!@ARGV) { @q = (1, 2, 3, 0, 4); my $c = 0; $c++ while f(); say "$c @q" }
if (!@ARGV) { @q = (0, 0, 3, 0, 4); my $c = 0; $c++ until f(); say "$c @q" }
if (!@ARGV) { @q = (); my $c = 0; $c++ while f(); say $c }
if (@ARGV) { say 'no' } else { @q = (5, 6); my $e; my $s = ''; $s .= $e while $e = f(); say $s }
for my $k (1 .. 3) { if ($k == 2) { @q = (1, 1, 0); my $c = 0; $c++ while f() && $k; say "$k $c" } }
sub g ($x) { return 'none' if !$x; my $s = ''; $s .= $x while $x = $n{$x}; return $s } say g('a'), g(''), g('b');
if (!@ARGV) { my $i = 0; do { $i++ } while $i < 3; say $i }
EOP
same 'do {...} while COND, in the same places' => <<'EOP';
my @q; sub f { return shift @q }
for my $k (1, 2) { @q = (1, 1, 0, 7); my $i = 0; do { $i++ } while f(); say "$k $i @q" }
for my $k (1, 2) { next if @ARGV; @q = (1, 1, 0, 7); my $i = 0; do { $i++ } while f(); say "$k $i @q" }
if (!@ARGV) { @q = (0, 0, 1, 7); my $i = 0; do { $i++ } until f(); say "$i @q" }
@q = (1, 1, 0, 7); my $i = 0; do { $i++ } while f(); say "$i @q";
EOP
same '... with a loop, an if or another in it, and two tests' => <<'EOP';
my @q; sub f { return shift @q }
for my $k (1, 2, 3) { my $i = 0; do { $i++; if ($i == 2) { $i += 10 } } while $i < 5 && $k > 1; say "$k $i" }
for my $k (1, 2) { my $s = ''; do { for my $j (1, 2) { $s .= "$k$j " } } while length($s) < 10; say $s }
for my $k (1, 2) { my $i = 0; do { my $j = 0; do { $j++ } while $j < 2; $i += $j } while $i < 5; say "$k $i" }
for my $k (1, 2) { my $i = 0; if ($k == 2) { do { $i++ } while $i < 4 } say "$k $i" }
EOP
same '... over the objects of a class' => <<'EOP';
use feature 'class'; no warnings 'experimental::class'; class Kl { field $name :param :reader; field $superclass :param :reader = undef; method is_class { return true } } my $p = Kl->new(name => 'P'); my $q = Kl->new(name => 'Q', superclass => $p); my %m = (a => $p, b => $q);
sub h ($k) { return $m{$k} } for my $k (qw(a b)) { my $c = h($k) // next; next if !$c->is_class; my @a; my $u = $c; push @a, $u->name while $u = $u->superclass; say "@a"; }
EOP
done_testing;
