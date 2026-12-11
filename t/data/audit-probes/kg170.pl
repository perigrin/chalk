sub g { $_[0] .= '!'; 'g' } sub f { return ('ab', 'cd') } for my $e (f()) { print "<", $e, g($e), ">"; print "[$e]" } print "\n";
