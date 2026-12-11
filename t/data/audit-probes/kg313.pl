sub h { $_[0] .= '!' } sub g { goto &h } my @a = ('ab', 'cd'); for (@a) { g($_); print "[$_]" } print "[@a]\n";
