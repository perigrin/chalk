my @x = (1, 2); sub c { push @x, 3; "c" } my ($p, $q) = ($x[-1], c()); print $p // "u", "\n";
