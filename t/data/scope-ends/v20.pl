use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @r; for my $i (1..3) { push @r, G->new($i) } pop @r; print "q "; $r[0] = 0; print "s "; undef @r; print "end\n";
