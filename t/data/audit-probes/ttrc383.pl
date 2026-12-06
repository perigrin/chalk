my @x = (1, 2); sub c { push @x, 3; "c" } my ($p, $q) = ($#x, c()); print $p // "u", "\n";
