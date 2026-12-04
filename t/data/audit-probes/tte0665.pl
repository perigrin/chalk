my $x = "abc"; my %k = (p => substr($x, 0, 1), q => ($x = "xyz")); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
