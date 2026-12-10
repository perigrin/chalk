my %h = (a => 1, b => 2); my @d; for my $k (sort keys %h) { push @d, delete $h{$k}; print scalar(keys %h) } print " @d\n";
