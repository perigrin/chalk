my @a = ('ab', 'cd'); for my $e (@a) { print "<", $e, ($e .= '!'), ">"; print "[$e]" } print "[@a]\n";
