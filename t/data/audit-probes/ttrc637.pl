my $x = "a\n"; sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(chomp($x)), "\n";
