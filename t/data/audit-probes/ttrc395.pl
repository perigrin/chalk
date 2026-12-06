my @x = (1, 2); sub c { push @x, 3; "c" } my ($p, $q) = (scalar(@x), c()); print $p // "u", "\n";
