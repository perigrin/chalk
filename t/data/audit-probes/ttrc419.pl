my @x = (1, 2); sub c { $x[1] = 9; "c" } my ($p, $q) = ($x[$#x], c()); print $p // "u", "\n";
