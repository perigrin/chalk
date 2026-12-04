our $x = 1; my %k = (p => $main::x, q => ($x = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
