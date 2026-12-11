my $c = 1; my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s>", $c ? $e : 'n'; $e .= '!'; print "[$e]" } print "[@a]\n";
