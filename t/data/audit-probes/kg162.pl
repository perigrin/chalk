sub g { $_[0] .= '!'; 'g' } my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s %s>", g($e), $e; print "[$e]" } print "[@a]\n";
