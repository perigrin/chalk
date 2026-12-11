my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { eval { die "<$e>\n" }; print $@ =~ s/\n//r; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
