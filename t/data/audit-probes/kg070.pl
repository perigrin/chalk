sub f { return ('ab', 'cd') } for my $e (f()) { printf "<%s>", $e; $e .= '!'; print "[$e]" } print "\n";
