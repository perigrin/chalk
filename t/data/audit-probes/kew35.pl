my %h = (a => 'az'); for my $v (values %h) { $v =~ s/q/Q/; $v++; print "[$v]" } print "[$h{a}]\n";
