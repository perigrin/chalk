sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } for my $e (f()) { g($e); g($e); print "[$e]" } print "\n";
