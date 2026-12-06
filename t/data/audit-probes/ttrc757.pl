my $x = "a"; sub c { $x = "z"; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(($x =~ /(a)/)[0]), "\n";
