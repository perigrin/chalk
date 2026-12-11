sub g { $_[0] .= '!' } my @a = ('ab', 'cd'); for my ($p, $q) (@a) { g($q); print "[$p$q]" } print "[@a]\n";
