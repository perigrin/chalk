my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($x->()), "\n";
