my @x = (1, 2); sub c { unshift(@x, 9); "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x[0], c()), "\n";
