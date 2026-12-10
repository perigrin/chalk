my %h = (a => 'xy'); for my $v (values %h) { $v .= '!'; $v =~ s/y/Y/; print "[$v]" } print "[$h{a}]\n";
