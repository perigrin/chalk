my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(${$w[0]}, c()), "\n";
