my %h = (ab => 1); for my $k (keys %h) { $k =~ s/(a)/$1$1/g; print "[$k]\n" }
