my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; eval { die "<$e>\n" }; print $@ =~ s/\n//r; print "[$e]" } print "[$h{a}$h{b}]\n";
