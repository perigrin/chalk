my %h = (a => 'xy'); for my $v (values %h) { $v =~ s/x/X/; if (1) { $v .= '!' } print "[$v]" } print "[$h{a}]\n";
