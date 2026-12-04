my %h = (a => {b => 1}); sub c { $h{a}{b} = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($h{a}{b}, c()), "\n";
