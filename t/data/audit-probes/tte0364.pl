my %h = (a => 1); sub c { $h{a} = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m((values %h), c()), "\n";
