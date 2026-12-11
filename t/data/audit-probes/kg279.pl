sub f { return ('ab', 'cd') } for my $e (f()) { ($e, my $t) = ('z', 1); print "[$e]"; } print "\n";
