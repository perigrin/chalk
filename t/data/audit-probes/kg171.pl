sub g { $_[0] .= '!'; 'g' } sub f { return ('ab', 'cd') } for my $e (f()) { printf "<%s %s>", $e, g($e); print "[$e]" } print "\n";
