my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = (do { 1; $x }, c()); print $p // "u", "\n";
