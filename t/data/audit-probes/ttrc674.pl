my $x = "a"; sub c { $x = "zzz"; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(length($x), c()), "\n";
