sub h { $_[0] .= '!' } sub g { h($_[0]) } my @a = ('ab', 'cd'); for my $e (@a) { g($e); print "[$e]"; } print "[@a]\n";
