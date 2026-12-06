my $x = "a"; sub rv { return $x } sub c { $x = 9; "c" } print join(",", map { $_ // "u" } rv(), c()), "\n";
