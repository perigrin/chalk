my $x = 1; my %k = (p => $x, q => (undef($x))); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
