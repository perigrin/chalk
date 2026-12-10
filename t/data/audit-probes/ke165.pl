my %h = (aab => 1); for my $k (keys %h) { $k =~ tr/a//d; print "[$k]\n" }
