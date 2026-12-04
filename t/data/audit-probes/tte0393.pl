my $r = [1, 2]; my %k = (p => @$r, q => ($r->[1] = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
