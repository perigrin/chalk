sub f { return (1, 2) } for my $e (f()) { my $s = sprintf("ab%n", $e); print "[$e]" } print "\n";
