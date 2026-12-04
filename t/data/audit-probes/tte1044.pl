my $x = 1; my $y = 5; sub c { ($x, $y) = ($y, $x); "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x, c()), "\n";
