my @x = (1, 2); sub c { push(@x, 9); "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(scalar(@x), c()), "\n";
