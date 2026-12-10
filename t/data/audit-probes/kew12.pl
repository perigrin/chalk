my %h = (a => 'xy'); for my $v (values %h) { my $n = ($v =~ s/x/X/); print "[$n $v]" } print "[$h{a}]\n";
