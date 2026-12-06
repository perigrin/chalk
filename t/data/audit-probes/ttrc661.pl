my $x = "a"; sub c { undef $x; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(defined($x)), "\n";
