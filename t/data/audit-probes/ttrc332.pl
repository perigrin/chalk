my $x = "a"; sub rv { $x } sub c { $x = 9; "c" } print rv(), c(), "\n";
