use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my %h = map { $_ => G->new($_) } qw(a b c d); delete @h{qw(a b)}; print "s "; my @k = delete @h{qw(c)}; print "k "; @k = (); print "l "; delete local $h{d}; print "end\n"; %h = ();
