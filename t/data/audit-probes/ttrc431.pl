my @x = (1, 2); sub c { $x[0] = 9; "c" } my ($p, $q) = (shift(@x), c()); print $p // "u", "\n";
