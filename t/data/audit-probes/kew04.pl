my %h = (a => "xy\n"); for my $v (values %h) { chomp $v; print "[$v]" } print "[$h{a}]\n";
