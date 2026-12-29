use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my $x = G->new(3); $x &&= 0; print "c "; $x ||= G->new(4); print "d "; $x &&= G->new(5); print "e "; $x //= G->new(6); print "f "; undef $x; print "g "; $x //= G->new(7); print "end\n";
