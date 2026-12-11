sub f { return (1, 5) } for my $e (f()) { printf "<%s %s>", $e, ++$e; print "[$e]" } print "\n";
