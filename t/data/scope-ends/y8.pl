use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c; for my $j (1..2) { my $g = G->new($j); next if $j == 1; push @c, sub { $g->n } } print "l "; @c = (); print "end\n";
