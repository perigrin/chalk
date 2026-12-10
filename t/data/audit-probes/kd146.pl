my %h = (a => 1, b => 2); my %seen; for my $k (sort keys %h) { $h{ uc $k } = $h{$k}; $seen{$k}++ } print join(',', sort keys %h), "\n";
