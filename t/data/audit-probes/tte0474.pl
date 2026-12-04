my $x = 1; my $z = 0; sub P::g { shift; $x = 9; join(",", map { $_ // "u" } @_) } print P->g(($z ? 0 : $x)), "\n";
