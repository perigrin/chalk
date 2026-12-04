my $x = 1; my $y = 5; my %k = (p => $x, q => (($x, $y) = ($y, $x))); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
