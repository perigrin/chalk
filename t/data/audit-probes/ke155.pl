my %h = (ab => 1); for my $k (keys %h) { next unless $k =~ s/a/A/; print "$k\n" }
