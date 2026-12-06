my $x = "a"; sub rv { $x } sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } rv()), "\n";
