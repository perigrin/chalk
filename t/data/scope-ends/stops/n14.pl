use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub g3 { exit 3 } END { print "END\n" } for my $i (1..2) { my $g = G->new($i); g3() if $i == 2 }
