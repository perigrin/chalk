my %h = (a => 'xy'); for my $v (values %h) { $v =~ s/x/X/; $v = 'z'; print "[$v]" } print "[$h{a}]\n";
