my %h = (aab => 1); for my $k (keys %h) { $k =~ s/a//g; print "[$k]\n" }
