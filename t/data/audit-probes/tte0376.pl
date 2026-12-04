my $r = [1, 2]; my %k = (p => $r->[0], q => ($r->[0] = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
