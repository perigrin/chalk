my @a = ('ab', 'cd'); sub f { return @a[0, 1] } for my $e (f()) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
