my @o; my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { push @o, $e; print "<@o>"; $e .= '!'; print "[$e]" } print "[@a @b]\n";
