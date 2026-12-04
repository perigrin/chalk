my @x = (1, 2); my $r = \@x; my %k = (p => $$r[0], q => ($x[0] = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
