my $x = "a b"; sub c { $x = "z"; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(split(/ /, $x)), "\n";
