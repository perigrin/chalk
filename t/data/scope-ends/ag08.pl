use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c; { my $g = G->new(1); push @c, sub { $g->n } } { my $h = G->new(2); push @c, sub { $h->n } } print "p "; undef @c; print "end\n";
