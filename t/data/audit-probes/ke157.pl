my %h = ("ab\n" => 1); for my $k (keys %h) { chomp $k; print "[$k]\n" }
