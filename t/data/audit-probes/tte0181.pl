my @x = (1, 2); sub c { $x[0] = 9; "c" } my $s = $x[0] . "," . c(); print "$s\n";
