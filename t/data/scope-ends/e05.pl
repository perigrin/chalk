use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
package X { sub DESTROY ($s) { print "X "; exit 5 } } { my $x = bless {}, "X"; } print "never\n";
