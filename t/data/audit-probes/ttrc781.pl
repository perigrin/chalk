my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } sub g { join(",", map { $_ // "u" } @_) } print g($&, c()), "\n";
