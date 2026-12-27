# ABOUTME: `&f;` and `&$ref;` hand on the caller's own @_: read, written, shifted, pushed or assigned by the callee,
# ABOUTME: before or after the caller's own shifts and copies of it, in a loop, an arm, a method's sub.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

while ( my $src = <DATA> ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh "use v5.42; use experimental 'class'; $src"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $src =~ s/\n//r or diag( $r->{why} // '' );
}
done_testing;
__DATA__
sub f { print "[@_]" } sub g { &f } g(1,2); g(); print "\n";
sub f { $_[0] = 9 } sub g { &f } my $x=1; g($x); print "$x\n";
sub f { shift @_; 1 } sub g { &f; print "[@_]\n" } g(1,2);
sub f { print "[@_]" } sub g { my $x = shift; &f; print "$x\n" } g(1,2,3);
sub f { print "[@_]" } sub g { my ($x,$y) = @_; &f; print "$x$y\n" } g(1,2,3);
sub f { print "[@_]" } sub g { my $r = \&f; &$r; print "\n" } g(1,2);
sub f { print "[@_]" } sub g { my $r = shift; &$r; print "\n" } g(\&f,1,2);
sub f { print scalar(@_), "\n" } &f;
sub f { print "none\n" } sub g { &f } g(1);
sub f { return $_[1] } sub g { return &f } print g(3,4), "\n";
sub f { $_[0]++ } sub g { &f } sub h { &g } my @a=(1,2); h($a[1]); print "@a\n";
my $c=1; my ($p,$q)=(1,2); sub f { $_[0] = 7 } sub g { &f } g($c ? $p : $q); print "$p$q\n";
sub f { print $_[0] } sub g { &f } my @a=(1,2); for my $x (@a) { g($x) } print "\n";
sub f { \$_[0] } sub g { &f } my $x=1; my $r=g($x); $$r=5; print "$x\n";
sub f { print "[@_]" } sub g { print scalar(@_); &f; print "$_[0]\n" } g(1,2);
sub f { push @_, 5; 1 } sub g { &f; print "[@_]\n" } g(1,2);
sub f { my ($a,$b)=@_; return $a.$b } sub g { my @l = (0,1); return &f } sub k { return g(@_) } print k("x","y"), "\n";
my $f = sub { print "[@_]" }; my $g = sub { &$f }; $g->(1,2); print "\n";
package A; sub new { bless {}, shift } sub m { print ref($_[0]), $_[1], "\n" } sub n { &m } package main; A->new->n(4);
sub f { return unless @_; my $x = shift; print $x; &f } f(1,2,3); print "\n";
sub f { @_ = (8,9); 1 } sub g { &f; print "[@_]\n" } g(1,2);
sub f { $_[1] = "z"; shift } sub g { my @r = (&f, &f); print "@r|@_\n" } my ($a,$b,$c)=(1,2,3); g($a,$b,$c); print "$a$b$c\n";
sub f { my $s=0; $s += $_ for @_; $s } sub g { return 0 if @_ > 5; push @_, 1; return &f + &g } print g(1), "\n";
sub f { die "x@_\n" } sub g { eval { &f; 1 } or print "e $@" } g(1,2);
sub f { wantarray ? "l" : defined(wantarray) ? "s" : "v" } sub g { &f } my @a=g(1); my $s=g(1); print "$a[0]$s\n";
sub f { my ($x) = @_; $x + 1 } sub g { my $v = &f; $v * 2 } print g(20), g("3"), "\n";
sub f { my ($x) = @_; "<$x>" } sub g { &f } print g("a"), g(1), g(1.5), "\n"; print f(3), "\n";
my %t = (a => sub { "a@_" }, b => sub { "b@_" }); sub d { my $k = shift; &{ $t{$k} } } print d("a",1,2), d("b",3), "\n";
sub f { $_[0] .= "!" } sub g { local $_ = 1; &f; } my %h=(k=>"v"); g($h{k}); print $h{k}, exists $h{q} ? 1 : 0, "\n";
sub f { $_[0] = 1 } sub g { &f } my %h; g($h{new}); print join(",", %h), "\n";
sub f { return @_ } sub g { my @l = &f; scalar(@l) . "@l" } print g(1..4), "\n"; my @z=(7,8); print g(@z, 9), "\n";
sub f { my $r = \$_[0]; $$r = 4 } sub g { my $o = $_[0]; &f; "$o$_[0]" } my $x = 2; print g($x), $x, "\n";
sub g { &nope } sub nope { "n" . scalar(@_) } print g(1,2,3), g, "\n";
sub f { print "[@_]" } sub g { for my $i (1..2) { &f; shift } } g(1,2,3); print "\n";
sub f { "f@_" } sub g { my $c = shift; $c ? &f : f(9) } print g(1,2), g(0,2), "\n";
