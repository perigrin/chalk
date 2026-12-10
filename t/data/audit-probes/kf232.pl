sub f { return ('ab', 'cd') } for my $e (my @t = f()) { $e =~ s/./X/; print "[$e]" } print "\n";
