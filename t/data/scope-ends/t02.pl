use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @r; for my $i (1..2) { for my $j (1..2) { my $g = G->new("$i$j"); push @r, $g if $i == $j; } print "o " } print "p "; pop @r; print "q "; @r = (); print "end\n";
