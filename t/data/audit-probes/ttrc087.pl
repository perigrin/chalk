my %x = (k => "a"); sub c { $x{k} = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g($x{k} =~ s/z/b/r, c()), "\n";
