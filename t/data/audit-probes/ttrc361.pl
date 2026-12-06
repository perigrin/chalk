my $x = "a"; sub c { $x = "zz"; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(substr($x, 0)), "\n";
