my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($$rx =~ s/z/b/r), "\n";
