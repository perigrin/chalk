my %h = (b => 2, a => 1); for my $k (sort keys %h) { $h{$k} .= '!'; print "[$k $h{$k}]" } print "\n";
