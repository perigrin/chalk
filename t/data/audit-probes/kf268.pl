sub f { return ('ab') } for my $e ((f()) x 2) { $e .= '!'; print "[$e]" } print "\n";
