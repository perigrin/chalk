my $x = "a"; sub c { $x .= "q"; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(($x =~ s/z/b/r)), "\n";
