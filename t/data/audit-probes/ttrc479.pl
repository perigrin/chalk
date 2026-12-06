my %x = (k => 1); sub c { %x = (j => 2); "c" } my ($p, $q) = (keys %x, c()); print $p // "u", "\n";
