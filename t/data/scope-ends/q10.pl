use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my $i = 0; my @c; while ($i < 2) { $i++; my $g = G->new($i); push @c, sub { $g->n } } @c = (); print "end\n";
