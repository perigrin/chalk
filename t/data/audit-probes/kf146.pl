sub g { $_[0] .= '!'; return 1 } sub f { return ('ab', 'cd') } for my $e (f()) { my $r = g($e); print "[$r$e]" } print "\n";
