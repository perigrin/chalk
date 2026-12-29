use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my $x = G->new(3); $x = $x && 0; print "c "; my $y = G->new(4); $y = $y || 0; print "d "; $y = $y ? G->new(5) : 1; print "e "; $y = $x ? 7 : 8; print "f ", "end\n";
