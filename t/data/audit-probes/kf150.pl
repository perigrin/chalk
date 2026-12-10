sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } for my $e (f()) { g($e); $e =~ s/a/A/; print "[$e]" } print "\n";
