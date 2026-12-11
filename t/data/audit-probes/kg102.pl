my @o; sub f { return ('ab', 'cd') } for my $e (f()) { push @o, $e; print "<@o>"; $e .= '!'; print "[$e]" } print "\n";
