sub f { return ('ab', 'cd') } for my $e (f()) { printf "<%s %s>", $e, "x"; $e .= '!'; print "[$e]" } print "\n";
