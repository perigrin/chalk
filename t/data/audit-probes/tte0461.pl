my $x = 1; my $z = 0; my %k = (p => ($z ? 0 : $x), q => ($x = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
