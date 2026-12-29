use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my $x; $x //= G->new(1); $x //= G->new(2); print "a "; $x &&= G->new(3); print "b "; $x ||= G->new(4); print $x->n, " "; $x &&= 0; print "c "; $x ||= G->new(5); print "d "; $x = 0; print "end\n";
