my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($x =~ s/$w/b/r), "\n";
