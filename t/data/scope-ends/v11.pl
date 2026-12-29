use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my %h; push @{ $h{l} }, G->new(4), G->new(5); $h{a} = G->new(3); delete $h{l}; print "d "; %h = (); print "end\n";
