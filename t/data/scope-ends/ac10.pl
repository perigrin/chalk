use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub t ($o) { return $o->n } sub g { t(G->new(1)) + t(G->new(2)) } my $r = g(); print "$r end\n";
