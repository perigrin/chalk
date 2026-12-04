my $x = 0; sub c { $x ||= 5; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x, c()), "\n";
