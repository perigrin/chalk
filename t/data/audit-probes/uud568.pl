our $x = 1; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($main::x, c()), "\n";
