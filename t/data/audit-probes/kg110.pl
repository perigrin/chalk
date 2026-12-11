use feature "say"; sub f { return ('ab', 'cd') } for my $e (f()) { say "<$e>"; $e .= '!'; print "[$e]" } print "\n";
