use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my ($x, $y) = (3, 4); ($x, $y) = ($y, $x); print $x, $y, "\n";
