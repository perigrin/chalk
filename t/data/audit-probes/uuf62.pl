$@ = "pre"; eval { 1 }; print "[$@]"; eval { die "x\n" }; my $e = $@; eval { 1 }; print "[$e][$@]\n";
