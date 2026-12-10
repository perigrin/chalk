sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/a/A/; print "[$e]" } print "\n";
