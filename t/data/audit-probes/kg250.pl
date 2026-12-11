sub h { $_[0] .= '!' } sub g { goto &h } my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { g($e); print "[$e]"; } print "[@a @b]\n";
