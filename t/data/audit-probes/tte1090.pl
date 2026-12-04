my $x = "a"; my %k = (p => $x, q => ($x x= 2)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
