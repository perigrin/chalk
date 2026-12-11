my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; eval { die [$e] }; print "<$@->[0]>"; print "[$e]" } print "[@a]\n";
