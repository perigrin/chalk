sub f { return ('ab', 'cd') } for my $e (f()) { my $s = sprintf("<%vd>", $e); print $s; $e .= '!'; print "[$e]" } print "\n";
