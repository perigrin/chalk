my $x = 1; my $t; sub c { $t = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(($t = $x), c()), "\n";
