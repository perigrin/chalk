my $x = 1; my $z; sub P::g { shift; $x = 9; join(",", map { $_ // "u" } @_) } print P->g(($z // $x)), "\n";
