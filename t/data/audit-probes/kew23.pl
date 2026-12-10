sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/a/A/ or $e =~ s/c/C/; print "[$e]" } print "\n";
