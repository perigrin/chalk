my $x = 0; my %k = (p => $x, q => ($x ||= 5)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
