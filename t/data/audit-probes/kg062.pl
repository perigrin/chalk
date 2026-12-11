sub f { return ('ab', 'cd') } for my $e (f()) { print STDOUT "<$e>"; $e .= '!'; print "[$e]" } print "\n";
