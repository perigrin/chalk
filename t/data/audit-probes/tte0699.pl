my @x = (1, 2); my %k = (p => scalar(@x), q => (push(@x, 9))); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
