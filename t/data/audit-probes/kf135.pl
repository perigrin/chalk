sub g { $_[0] = 'z' } sub f { return ('ab', 'cd') } for my $e (f()) { g($e); print "[$e]" } print "\n";
