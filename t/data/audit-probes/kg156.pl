my @a = ('ab', ''); for my $e (@a) { printf "<%s>", $e || 'z'; $e .= '!'; print "[$e]" } print "[@a]\n";
