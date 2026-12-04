my $x = 1; my @q = (\$x); my %k = (p => ${$q[0]}, q => ($x = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
