my $x = "a"; sub rv { return $x } sub c { $x = 9; "c" } my ($p, $q) = (rv(), c()); print $p // "u", "\n";
