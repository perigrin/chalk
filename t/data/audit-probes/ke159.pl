my %h = (ab => 1); for my $k (keys %h) { $k .= 'z'; $k =~ s/a/A/; print "[$k]\n" }
