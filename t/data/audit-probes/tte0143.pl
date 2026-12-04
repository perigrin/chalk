our $x = 1; sub c { $x = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($main::x, c()), "\n";
