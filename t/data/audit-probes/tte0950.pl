my @x = (1, 2); sub P::g { shift; push(@x, 9); join(",", map { $_ // "u" } @_) } print P->g(pop(@x)), "\n";
