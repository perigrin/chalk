my @x = (1, 2); sub c { $x[0] = 9; "c" } my $s = (grep { 1 } @x) . "," . c(); print "$s\n";
