my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; eval { die "<$e>\n" }; print $@ =~ s/\n//r; print "[$e]" } print "[@a]\n";
