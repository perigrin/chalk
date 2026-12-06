my $x = "a"; sub c { $x = "z"; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(sprintf("%s", $x)), "\n";
