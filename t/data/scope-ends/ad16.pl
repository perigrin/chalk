use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my $c = sub ($x) { print $x->n, $x->n, " " }; $c->(G->new(1)); print "end\n";
