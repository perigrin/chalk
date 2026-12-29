use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
package Y { sub new { bless {}, shift } sub DESTROY { my $s = shift; bless $s, "G"; $s->{n} = 3; print "Y " } } { my $y = Y->new; } print "end\n";
