sub apply(&@) { my $c = shift; $c->() for @_; return } my @a = ('a', 'b'); for my $i (1, 2) { apply { $_ .= $i } @a; print "[@a]" } print "\n";
