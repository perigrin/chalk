my %h = (a => 'xy'); for my $v (values %h) { $v =~ s/y/Y/; $v .= '!'; print "[$v]" } print "[$h{a}]\n";
