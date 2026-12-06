my $x = "a"; sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($x =~ s/z/b/r =~ s/y/c/r), "\n";
