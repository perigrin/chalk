my %h = (a => 'ab', b => 'cd'); for my $e (@h{sort keys %h}) { $e =~ s/./X/; print "[$e]" } print "[$h{a}$h{b}]\n";
