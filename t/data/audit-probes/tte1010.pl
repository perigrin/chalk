my $x = 1; sub c { undef($x); "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x, c()), "\n";
