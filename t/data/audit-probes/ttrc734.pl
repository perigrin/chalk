my $x = "a b"; sub c { $x = "z"; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(split(/ /, $x), c()), "\n";
