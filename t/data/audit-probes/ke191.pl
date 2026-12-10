sub f { return ('ab') } for my $e (f()) { $e =~ s/z/Z/; print "[$e]\n" }
