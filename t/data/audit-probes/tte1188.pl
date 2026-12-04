my %h = (a => {b => 1}); sub P::g { shift; $h{a}{b} = 9; join(",", map { $_ // "u" } @_) } print P->g($h{a}{b}), "\n";
