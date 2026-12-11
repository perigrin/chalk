sub h { $_[0] .= '!' } sub g { goto &h } sub f { return ('ab', 'cd') } for my $e (f()) { g($e); print "[$e]"; } print "\n";
