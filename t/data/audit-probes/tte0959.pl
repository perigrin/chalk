my %h = (a => 1, b => 2); sub c { $h{a} = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(delete $h{a}, c()), "\n";
