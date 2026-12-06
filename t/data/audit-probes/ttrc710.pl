my $x = "a"; sub c { $x = "z"; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(join("", $x), c()), "\n";
