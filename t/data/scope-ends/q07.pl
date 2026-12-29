use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my %c; for my $i (1..2) { my $g = G->new($i); $c{$i} = sub { $g->n } } delete $c{1}; print "m "; delete $c{2}; print "end\n";
