my @x = (1, 2); my $i = 0; my %k = (p => $x[$i], q => ($x[0] = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
