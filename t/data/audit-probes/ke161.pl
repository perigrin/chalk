my %h = (ab => 1); for my $k (keys %h) { $k =~ s/a/A/; my $u = uc $k; print "[$u]\n" }
