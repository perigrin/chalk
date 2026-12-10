my %h = (a => 'ab'); for my $k (keys %h) { $h{$k} =~ s/a/A/; $k =~ s/a/A/; print "[$k $h{a}]" } print "\n";
