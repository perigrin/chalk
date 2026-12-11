sub g { $_[1] .= '!' } sub f { return ('ab', 'cd') } for my $e (f()) { g(1, $e); print "[$e]" } print "\n";
