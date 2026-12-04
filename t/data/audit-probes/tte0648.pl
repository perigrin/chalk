my $x = 1; my $t; my %k = (p => ($t = $x), q => ($t = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
