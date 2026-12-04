my %h = (a => 1); sub P::g { shift; $h{a} = 9; join(",", map { $_ // "u" } @_) } print P->g((values %h)), "\n";
