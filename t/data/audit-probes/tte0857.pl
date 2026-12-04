my @x = (3, 1, 2); sub c { $x[1] = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m((sort { $a <=> $b } @x), c()), "\n";
