my @a = ('ab', 'cd'); for my $e (@a) { eval { die "<$e>\n" }; print $@ =~ s/\n//r; $e .= '!'; print "[$e]" } print "[@a]\n";
