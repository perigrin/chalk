my @x = (3, 1, 2); sub P::g { shift; $x[1] = 9; join(",", map { $_ // "u" } @_) } print P->g((sort { $a <=> $b } @x)), "\n";
