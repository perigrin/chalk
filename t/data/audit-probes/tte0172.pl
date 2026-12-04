my @x = (1, 2); my %k = (p => $x[0], q => ($x[0] = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
