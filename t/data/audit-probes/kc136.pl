my %h = map { $_ => 1 } 1 .. 4; for my $k (sort keys %h) { delete $h{ $k + 1 } } print join(',', sort keys %h), "\n";
