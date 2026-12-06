my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($1), "\n";
