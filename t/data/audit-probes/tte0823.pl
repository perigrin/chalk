my ($x, $y) = (1, 2); sub c { $y = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(($x, $y), c()), "\n";
