my @x = (1, 2); sub c { $x[0] = 9; "c" } my $s = shift(@x) . "," . c(); print "$s\n";
