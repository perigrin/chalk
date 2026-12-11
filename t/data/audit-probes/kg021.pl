my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { eval { die [$e] }; print "<$@->[0]>"; $e .= '!'; print "[$e]" } print "[@a @b]\n";
