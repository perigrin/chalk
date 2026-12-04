my $x = 1; sub w { $_[0] = 9 } my %k = (p => $x, q => (w($x))); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
