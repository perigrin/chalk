my @a = ('ab', ''); for my $e (@a) { printf "<%s>", $e && 'y'; $e .= '!'; print "[$e]" } print "[@a]\n";
