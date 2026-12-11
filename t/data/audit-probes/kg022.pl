sub f { return ('ab', 'cd') } for my $e (f()) { eval { die [$e] }; print "<$@->[0]>"; $e .= '!'; print "[$e]" } print "\n";
