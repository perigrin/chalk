sub f { return ('ab', 'cd', 'ef') } for my $e ((f())[0, 2]) { $e =~ s/./X/; print "[$e]" } print "\n";
