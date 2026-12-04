my $x = 1; my $r = \$x; my %k = (p => $$r, q => ($x = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
