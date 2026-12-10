my %h = (ab => 1); for my $k (keys %h) { (my $t = $k) =~ s/a/A/; $k =~ s/b/B/; print "$t $k\n" }
