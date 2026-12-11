my @a = ('ab', 'cd'); for my $e (@a) { my $s = sprintf("<%vd>", $e); print $s; $e .= '!'; print "[$e]" } print "[@a]\n";
