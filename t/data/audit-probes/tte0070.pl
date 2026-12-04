my $x = "ab"; my %k = (p => $x, q => (chop($x))); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
