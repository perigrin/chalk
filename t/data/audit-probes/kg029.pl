my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { print join(",", "<", $e, ">"); $e .= '!'; print "[$e]" } print "[@a @b]\n";
