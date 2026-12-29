use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c; for my $i (1..2) { my %g = (a => G->new($i)); push @c, \%g; } print "l "; shift @c; print "m "; @c = (); print "end\n";
