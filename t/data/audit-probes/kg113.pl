my @a = ('ab', 'cd'); for my $e (@a) { my $s = sprintf("<%s>", $e); print $s; $e .= '!'; print "[$e]" } print "[@a]\n";
