local $_ = 1; my %k = (p => $_, q => ($_ = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
