my @a = ('ab', 'cd'); for my $e (@a) { eval { die [$e] }; print "<$@->[0]>"; $e .= '!'; print "[$e]" } print "[@a]\n";
