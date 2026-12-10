my %h = (a => "xy\n"); for my $v (values %h) { $v =~ s/x/X/; chomp $v; print "[$v]" } print "[$h{a}]\n";
