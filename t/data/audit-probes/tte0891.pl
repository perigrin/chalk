my @x = (1, 2); sub c { $x[0] = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m((grep { 1 } @x), c()), "\n";
