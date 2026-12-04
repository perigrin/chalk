my $x = "ab"; my %k = (p => lc($x), q => ($x = "CD")); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
