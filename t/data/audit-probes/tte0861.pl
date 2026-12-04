my @x = (3, 1, 2); sub c { $x[1] = 9; "c" } my $s = (sort { $a <=> $b } @x) . "," . c(); print "$s\n";
