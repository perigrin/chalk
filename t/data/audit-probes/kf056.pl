sub g { $_[0] =~ s/a/A/ } sub f { return ('ab', 'cd') } for my $e (f()) { g($e); print "[$e]" } print "\n";
