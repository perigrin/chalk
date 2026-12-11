sub f { return ('ab', 'cd') } for my $e (f()) { printf "<%s|%s>", $e, $e; $e .= '!'; print "[$e]" } print "\n";
