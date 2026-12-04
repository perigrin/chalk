my $x = 1; sub P::g { shift; $x = 9; join(",", map { $_ // "u" } @_) } print P->g(($x .= "a")), "\n";
