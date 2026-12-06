my $x = "a"; sub rv { return $x } sub c { $x = 9; "c" } print rv(), c(), "\n";
