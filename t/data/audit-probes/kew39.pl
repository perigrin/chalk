sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/a/A/; $e .= '!'; $e =~ tr/!/?/; print "[$e]" } print "\n";
