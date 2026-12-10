sub f { return ('ab') } for my $e (f()) { $e =~ s/a/A/ if $e; print "[$e]\n" }
