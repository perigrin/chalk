my $x = "a"; sub c { $x = "z"; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(join("", $x)), "\n";
