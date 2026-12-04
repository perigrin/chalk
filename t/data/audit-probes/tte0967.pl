my %h = (a => 1, b => 2); sub P::g { shift; $h{a} = 9; join(",", map { $_ // "u" } @_) } print P->g(delete $h{a}), "\n";
