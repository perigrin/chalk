my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($$w), "\n";
