sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/./X/; last } print "ok\n";
