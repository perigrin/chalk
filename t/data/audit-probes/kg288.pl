sub f { return ('ab', 'cd') } for my $e (f()) { printf "<%s>", $e .= '!'; print "[$e]"; } print "\n";
