sub h { $_[0] .= '!' } sub g { h(@_) } sub f { return ('ab', 'cd') } for my $e (f()) { g($e); print "[$e]"; } print "\n";
