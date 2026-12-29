use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my $y = G->new(3); $y &&= undef; print "a "; print defined $y ? 1 : 0, " end\n";
