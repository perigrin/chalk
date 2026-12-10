my %h = (ab => 1); for my $k (keys %h) { $k =~ s/a/A/; $k .= 'z'; print "[$k]\n" }
