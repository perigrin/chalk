my %h = (ab => 1); for my $k (keys %h) { if ($k =~ s/a/A/) { print "y $k\n" } }
