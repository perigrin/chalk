use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my ($x, @r) = (G->new(1), G->new(2), G->new(3)); ($x) = @r; print "a "; @r = (); print "b "; ($x, my $y) = (undef, $x); print "c "; undef $y; print "end\n";
