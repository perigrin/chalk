my @x = (3, 1, 2); my %k = (p => (sort { $a <=> $b } @x), q => ($x[1] = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
