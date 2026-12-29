use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my %h; $h{a} //= G->new(1); $h{a} ||= G->new(2); $h{a} &&= G->new(3); print "a "; push @{ $h{l} }, G->new(4), G->new(5); print "b "; shift @{ $h{l} }; print "c "; delete $h{l}; print "d "; %h = (); print "end\n";
