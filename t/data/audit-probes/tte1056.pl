my $x = 1; my %k = (p => $x, q => (do { $_ = 9 for $x; 0 })); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
