sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/a/A/; g($e); print "[$e]" } print "\n";
