my $x = "a"; sub c { $x = "zzz"; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(length($x)), "\n";
