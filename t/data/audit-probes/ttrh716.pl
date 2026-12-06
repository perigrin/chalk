my $x = []; my @l = ($x->[1]++, $x->[1]++, $x->[1]); print join(",", map { $_ // "u" } @l), "\n";
