local $_ = 1; sub P::g { shift; $_ = 9; join(",", map { $_ // "u" } @_) } print P->g($_), "\n";
