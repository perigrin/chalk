my $x = 1; sub w { $_[0] = 9 } sub c { w($x); "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x, c()), "\n";
