my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { my $s = sprintf("<%s>", $e); print $s; $e .= '!'; print "[$e]" } print "[@a @b]\n";
