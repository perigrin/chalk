local $_ = 1; sub c { $_ = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($_, c()), "\n";
