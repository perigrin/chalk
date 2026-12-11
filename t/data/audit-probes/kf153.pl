sub h { $_[0] .= '?' } sub g { h($_[0]) } sub f { return ('ab') } for my $e (f()) { g($e); print "[$e]\n" }
