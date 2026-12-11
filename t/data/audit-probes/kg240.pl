sub h { $_[0] .= '!' } sub g { h($_[0]) } my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { g($e); print "[$e]"; } print "[@a @b]\n";
