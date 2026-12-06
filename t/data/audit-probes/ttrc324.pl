my $x = "a"; sub rv { $x } sub c { $x = 9; "c" } my @l = (rv(), c()); print join(",", map { $_ // "u" } @l), "\n";
