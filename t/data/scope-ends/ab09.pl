use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-z01"; my $b = nf(); { open(my $o, ">", $P); print $o "a"; print nf() - $b; } print nf() - $b, "\n";
