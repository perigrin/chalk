my $x = 1; my %k = (p => $x, q => ($x .= "z")); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
