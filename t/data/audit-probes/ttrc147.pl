my $x = "a"; sub c { $x = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g($x =~ tr/z/b/r, c()), "\n";
