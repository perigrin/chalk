sub f { return ('ab', 'cd') } for my $e (f()) { eval { die "<$e>\n" }; print $@ =~ s/\n//r; $e .= '!'; print "[$e]" } print "\n";
