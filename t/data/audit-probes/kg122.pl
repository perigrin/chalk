my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; my $s = sprintf("<%vd>", $e); print $s; print "[$e]" } print "[@a]\n";
