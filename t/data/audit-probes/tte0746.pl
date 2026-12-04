"a" =~ /(a)/; sub P::g { shift; "b" =~ /(b)/; join(",", map { $_ // "u" } @_) } print P->g($1), "\n";
