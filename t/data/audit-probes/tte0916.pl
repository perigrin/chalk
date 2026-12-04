my @x = (1, 2); sub P::g { shift; $x[0] = 9; join(",", map { $_ // "u" } @_) } print P->g((map { $_ } @x)), "\n";
