my %h = (a => 'ab'); my $k = 'a'; for my $e (@h{$k}) { $e =~ s/./X/; print "[$e]" } print "[$h{a}]\n";
