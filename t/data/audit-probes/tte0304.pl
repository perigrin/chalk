my @x = (1, 2); sub P::g { shift; $x[1] = 9; join(",", map { $_ // "u" } @_) } print P->g(@x[0, 1]), "\n";
