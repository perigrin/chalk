my $x = 1; my $cf = sub { $x }; my %k = (p => $cf->(), q => ($x = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
