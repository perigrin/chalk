sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } for (f()) { g($_); print "[$_]" } print "\n";
