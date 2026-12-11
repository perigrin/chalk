sub g { $_ .= '!' for @_ } sub f { return ('ab', 'cd') } for my $e (f()) { g($e); print "[$e]"; } print "\n";
