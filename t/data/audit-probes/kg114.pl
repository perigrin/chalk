my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; my $s = sprintf("<%s>", $e); print $s; print "[$e]" } print "[@a]\n";
