sub f { return ('ab') } for my $e (f()) { $e =~ tr/a-z//; print "[$e]\n" }
