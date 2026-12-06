my $x = "a"; sub rv { $x } sub c { $x = 9; "c" } my ($p, $q) = (rv(), c()); print $p // "u", "\n";
