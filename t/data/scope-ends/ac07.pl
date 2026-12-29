use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f { return f2(G->new(1), G->new(2)) } sub f2 { return scalar @_ } my $n = f(); print "$n end\n";
