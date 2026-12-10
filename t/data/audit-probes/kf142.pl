sub g { $_[0] .= '!' } my @a = ('ab', 'cd'); for my $e (@a) { g($e); print "[$e]" } print "[@a]\n";
