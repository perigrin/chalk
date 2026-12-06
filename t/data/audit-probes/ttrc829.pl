my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } sub g { join(",", map { $_ // "u" } @_) } print g($$w, c()), "\n";
