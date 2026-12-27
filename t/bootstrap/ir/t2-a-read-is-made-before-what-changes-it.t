# ABOUTME: A hash read by a list assign, a sorted array changed in place, $@ read before a die, and a
# ABOUTME: swap of variables a list assign gave: each read is made before the store or die that changes it.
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
my %h=(a=>1); my ($x,$y)=%h; $h{a}=2; print "$x$y\n";
my %h=(a=>1); my ($x,$y)=%h; delete $h{a}; print $x//"u", $y//"u", "\n";
for my $i (1..2) { my %h=(a=>$i); my ($x,$y)=%h; $h{a}=7; print "$x$y\n"; }
my %h=(a=>1); sub f { $h{a}=5; 1 } my ($x,$y)=%h; f(); print "$x$y\n";
my %h=(a=>1); $h{a}=5; my ($x,$y)=%h; $h{a}=9; print "$x$y\n";
our $z=0; my %h=(a=>1); $z=1; my ($x,$y)=%h; $h{a}=9; $z=2; print "$x$y$z\n";
sub g { 4 } my %h=(a=>g()); my ($x,$y,$w)=(%h, g()); $h{a}=9; print "$x$y$w\n";
my %h=(a=>1); my ($x,$y)=%h; for (1..2) { $h{a}++; print "$x$y$h{a}\n"; }
our $c=1; my %h=(a=>1); my ($x,$y)=%h; if ($c) { $h{a}=2 } print "$x$y$h{a}\n";
my %h=(a=>1); my ($x,$y)=%h; my %g=%h; $h{a}=2; print "$x$y$g{a}\n";
my @a=("b","a"); my @s = sort @a; $_ .= "!" for @s; print "@a|@s\n";
my @a=("b","a"); my @s = reverse @a; $_ .= "!" for @s; print "@a|@s\n";
my @s = split /,/, "a,b"; $_ .= "!" for @s; print "@s\n";
for my $k (1..2) { my @s = sort "b", "a$k"; $_ .= "!" for @s; print "@s\n"; }
my @a=("b","a"); my @s = sort @a; s/a/c/ for @s; print "@a|@s\n";
my @a=("b","a"); my @s = sort @a; for my $e (@s) { $e = uc $e; } print "@a|@s\n";
my @a=("b","a"); my @s = sort @a; tr/a/z/ for @s; my $n = 0; $n += length for @s; print "@s$n\n";
for my $k (1..2) { my @s = sort "b", "a"; $_ .= "!" for @s; print "@s\n"; }
for my $k (1..2) { my @s = split /,/, "a,b"; $_ .= $k for @s; print "@s\n"; }
my @a = ("b","a"); sub f { my @s = sort @_; $_ .= "!" for @s; return "@s" } print f(@a), f("q"), "@a\n";
my @a=("b","a"); my @s = sort @a; $_ .= "!" for @s[0,1]; print "@a|@s\n";
my @a=("b","a"); my @s = sort @a; $s[0] = "z"; push @s, "y"; print "@a|@s\n";
my @a=("b","a"); my @s = sort @a; my $r = \$s[0]; $$r = "q"; print "@a|@s\n";
my @a=("b","a"); sub w { $_[0] = "w" } my @s = sort @a; w($_) for @s; print "@a|@s\n";
use feature 'try'; try { die "a\n" } catch ($e) { print "[$@]$e" }
use feature 'try'; sub f { die "a\n" } try { f() } catch ($e) { print "[$@]$e" }
use feature 'try'; sub f { die "a\n" if $_[0]; 1 } for (0,1) { try { f($_); print "ok[$@]\n" } catch ($e) { print "[$@]$e" } }
use feature 'try'; sub f { try { die "a\n" } catch ($e) { return "[$@]$e" } } print f(), f();
my $m = $@; eval { die "a\n" }; print "[$m][$@]";
use feature 'try'; my $u; $@ = "k"; try { my $y = $$u; print "no" } catch ($e) { print "[$@]" } print "[$@]\n";
my $s = "hello world"; my ($w1,$w2) = $s =~ /(\w+) (\w+)/; ($w1,$w2) = ($w2,$w1) if $w1 lt $w2; print "$w1 $w2\n";
my $s = "a b"; my ($p,$q) = $s =~ /(\w) (\w)/; if ($p lt $q) { ($p,$q) = ($q,$p) } print "$p $q\n";
my $s = "a b"; my ($p,$q) = $s =~ /(\w) (\w)/; ($p,$q) = ($q,$p); print "$p $q\n";
my ($p,$q) = split / /, "a b"; ($p,$q) = ($q,$p) if $p lt $q; print "$p $q\n";
my ($p,$q,$r) = split / /, "a b c"; ($p,$q) = ($q,$r); ($q,$r) = ($r,$p); print "$p $q $r\n";
my ($p,$q) = split / /, "a b"; ($p,$q) = ($q,$p); ($p,$q) = ($q,$p); ($q,$p) = ($p,$q); print "$p $q\n";
my ($p,$q) = split / /, "3 9"; for (1..3) { ($p,$q) = ($q % $p, $p) if $p; } print "$p $q\n";
my ($p,$q) = split / /, "3 9"; ($p,$q) = ($q,$p+1); print "$p $q\n";
PROGRAMS
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $src ) or diag $r->{why};
}

done_testing;
