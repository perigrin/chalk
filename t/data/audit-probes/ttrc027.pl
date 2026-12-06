my $x = "a"; sub c { $x = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g($x =~ s/a/b/r =~ s/y/c/r, c()), "\n";
