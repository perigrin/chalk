my $x = 1; my $t; sub P::g { shift; $t = 9; join(",", map { $_ // "u" } @_) } print P->g(($t = $x)), "\n";
