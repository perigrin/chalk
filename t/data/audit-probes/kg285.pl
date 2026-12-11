sub f { return ('ab', 'cd') } for my $e (f()) { print "<", $e .= '!', ">"; print "[$e]"; } print "\n";
