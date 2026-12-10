my %h = (a => 'xy'); for my $v (values %h) { $v =~ tr/x/X/; chop $v; print "[$v]" } print "[$h{a}]\n";
