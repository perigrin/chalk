my %h = (a => 'xy'); for my $v (values %h) { $v =~ s/x/X/; $v x= 2; print "[$v]" } print "[$h{a}]\n";
