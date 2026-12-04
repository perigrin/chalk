my ($x, $y) = (1, 2); sub P::g { shift; $y = 9; join(",", map { $_ // "u" } @_) } print P->g(($x, $y)), "\n";
