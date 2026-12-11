my @o; my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; push @o, $e; print "<@o>"; print "[$e]" } print "[@a]\n";
