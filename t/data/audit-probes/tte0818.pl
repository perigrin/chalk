my ($x, $y) = (1, 2); my %k = (p => ($x, $y), q => ($y = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
