my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($x =~ s/$p/b/r), "\n";
