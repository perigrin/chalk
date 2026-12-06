my $x = 1; sub c { $x = 9; "c" } sub g { join(",", @_) } print g($x++, c()), "\n";
