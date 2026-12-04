my $x = "a"; sub c { $x x= 2; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x, c()), "\n";
