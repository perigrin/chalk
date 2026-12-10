my %h = (a => 'xy'); for my $v (values %h) { $v =~ s/x/X/; $v = uc $v; print "[$v]" } print "[$h{a}]\n";
