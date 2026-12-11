my @o; my @a = ('ab', 'cd'); for my $e (@a) { push @o, $e; print "<@o>"; $e .= '!'; print "[$e]" } print "[@a]\n";
