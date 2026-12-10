sub f { return ('ab', 'cd') } for my $e (f()) { my $c = chop $e; print "[$c$e]" } print "\n";
