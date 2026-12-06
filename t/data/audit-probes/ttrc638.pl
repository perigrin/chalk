my $x = "a\n"; sub c { $x = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(chomp($x), c()), "\n";
