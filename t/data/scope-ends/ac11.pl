use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub g { return G->new(1)->n + G->new(2)->n } my $r = g(); print "$r end\n";
