my ($x, $y) = (1, 2); sub c { $y = 9; "c" } my $s = ($x, $y) . "," . c(); print "$s\n";
