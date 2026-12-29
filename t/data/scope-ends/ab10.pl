use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-z02"; my $b = nf(); my @h; for my $i (1..3) { open(my $o, ">", "$P$i"); push @h, $o } print nf() - $b; @h = (); print nf() - $b, "\n";
