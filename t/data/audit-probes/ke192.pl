sub f { return ('ab') } for my $e (f()) { $e =~ tr/z/Z/; print "[$e]\n" }
