"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($1, c()), "\n";
