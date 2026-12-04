my $x = 1; sub c { do { $_ = 9 for $x; 0 }; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x, c()), "\n";
