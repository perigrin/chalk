my %h = (a => 'xy'); for my $v (values %h) { $v =~ tr/x/X/; $v = $v . '!'; print "[$v]" } print "[$h{a}]\n";
