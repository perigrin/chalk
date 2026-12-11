sub f { return ('ab', 'cd') } for my $e (f()) { print join(",", "<", $e, ">"); $e .= '!'; print "[$e]" } print "\n";
