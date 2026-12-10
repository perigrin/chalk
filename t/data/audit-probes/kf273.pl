sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ /(.)/; $e .= $1; print "[$e]" } print "\n";
