my %h = (a => 1, b => 2, c => 3); for my $k (keys %h) { delete $h{$k} if $h{$k} > 1 } print join(',', sort keys %h), "\n";
