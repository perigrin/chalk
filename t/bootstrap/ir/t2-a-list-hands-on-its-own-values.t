# ABOUTME: The value of an eval in a list is a copy, a list assign returned or counted is its targets, and
# ABOUTME: a closure over a slice element in a foreach captures the element itself.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# Each program prints what perl prints.
for my $src ( split /\n/, <<'PROGRAMS' ) {
my $x = "a"; sub c { $x = 9; "c" } sub r { return (eval { $x }, c()) } print join(",", map { $_ // "u" } r()), "\n";
my $x = "a"; sub c { $x = 9; "c" } sub r { my $y = 1; return (eval { die "q\n" if !$y; $x }, c()) } print join(",", r()), "\n";
my @x = (1,2); sub c { @x = (9); "c" } sub r { return (eval { @x }, c()) } print join(",", r()), "\n";
my @x = (1,2); sub c { $x[0] = 9; "c" } sub r { return (eval { @x }, c()) } print join(",", r()), "\n";
my %x = (1,2); sub c { $x{1} = 9; "c" } sub r { return (eval { %x }, c()) } print join(",", r()), "\n";
my $x = "a"; sub c { $x = 9; "c" } sub r { my $n = shift; return (eval { die "z\n" if $n; $x }, c()) } print join(",", r(0)), "|", join(",", r(1)), "\n";
sub c1 { my $x = shift; return "t" if $x; ($x) = () } my @a = c1(0); my $s = c1(0); print scalar(@a), defined $a[0] ? "d" : "u", $s, c1(1), "\n";
sub c1 { my $x = shift; return "t" if $x; ($x) = (5,6) } my @a = c1(0); my $s = c1(0); print "@a|$s|", c1(1), "\n";
sub c1 { my $x = shift; if ($x) { return ("p","q") } ($x) = () } my @a = c1(0); my $s = c1(0); my @b = c1(1); my $t = c1(1); print scalar(@a), "|$s|@b|$t\n";
sub c1 { my $x = shift; if ($x) { return ("p","q") } ($x, my $y) = (7,8,9) } my @a = c1(0); my $s = c1(0); my @b = c1(1); print "@a|$s|@b\n";
sub c1 { my ($x,$y); ($x,$y) = (5,6,7) } my @a = c1(); my $s = c1(); print "@a|$s\n";
sub c1 { my ($x,$y); ($x,undef,$y) = (5,6) } my @a = c1(); my $s = c1(); print scalar(@a), defined $a[2] ? 1 : 0, "$a[1]|$s\n";
sub c1 { my $x = shift; return "t" if $x; my ($p, $q) = (4, 5, 6); } if (c1(0)) { print "y" } print scalar(my @l = c1(0)), "\n";
my ($x,@a); my $n = () = (($x, @a) = (7, 8, 9)); print "$n|$x @a\n";
my ($x,%h); my $n = () = (($x, %h) = (7, 8, 9)); print "$n|$x $h{8}\n";
my ($x,@a); my $n = () = (5, (($x, @a) = (7, 8, 9)), 6); print "$n\n";
my (@a); sub l { (1,2,3) } my $n = () = ((my $x, @a) = l()); print "$n|$x|@a\n";
my ($x,%h); my $n = () = (($x, %h) = (1, 2, 3, 2, 4)); print "$n\n";
my ($x,@a); my $n = () = (($x, @a) = (7, 8, 9), @a); print "$n\n";
my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $c = sub { $e }; $e .= '!'; print "[", $c->(), "]" } print "[$h{a}$h{b}]\n";
my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $c = sub { $e .= '?' }; $c->(); print "[$e]" } print "[$h{a}$h{b}]\n";
my %h = (a => 1); for my $e (@h{qw(a z)}) { my $c = sub { $e }; $e = 5; print $c->() } print join(",", map { "$_$h{$_}" } sort keys %h), "\n";
PROGRAMS
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $src ) or diag $r->{why};
}

done_testing;
