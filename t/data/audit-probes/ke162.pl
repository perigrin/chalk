my %h = (ab => 1); for my $k (keys %h) { $k =~ s/a/A/; print length($k), "\n" }
