my @h = ('xy'); for my $v (@h[0]) { $v =~ s/x/X/; $v .= '!'; print "[$v]" } print "[$h[0]]\n";
