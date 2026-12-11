my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { eval { die "<$e>\n" }; print $@ =~ s/\n//r; $e .= '!'; print "[$e]" } print "[@a @b]\n";
