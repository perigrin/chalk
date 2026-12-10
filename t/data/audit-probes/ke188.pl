sub f { return ('ab') } for my $e (f()) { chop $e; print "[$e]\n" }
