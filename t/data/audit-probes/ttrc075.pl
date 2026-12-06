my @x = ("a"); sub c { $x[0] = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g($x[0] =~ s/z/b/r, c()), "\n";
