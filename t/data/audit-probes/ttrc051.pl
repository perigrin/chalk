my $x = "a"; sub c { $x .= "q"; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(($x =~ s/z/b/r), c()), "\n";
