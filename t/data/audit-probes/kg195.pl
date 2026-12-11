sub g { $_[0] .= '!' } my @a = ('ab', 'cd'); for my $e (@a) { g(($e, 1)[0]); print "[$e]" } print "[@a]\n";
