my %h = (a => 1, b => 2, c => 3); my $n = 0; while (my $k = each %h) { $n += $h{$k}; $h{$k} = 0 } print "$n ", join(',', map { $h{$_} } sort keys %h), "\n";
