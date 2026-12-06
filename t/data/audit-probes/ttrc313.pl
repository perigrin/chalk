my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(lv()), "\n";
