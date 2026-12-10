sub f { return ('ab') } for my $e (f()) { $e =~ s/a/A/ for 1; print "[$e]\n" }
