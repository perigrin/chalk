my $x = "a"; sub c { undef $x; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(defined($x), c()), "\n";
