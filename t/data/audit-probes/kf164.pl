sub g { $_[0] .= '!' } my @a = ('ab', 'cd'); for my $e (reverse @a) { g($e); print "[$e]" } print "[@a]\n";
