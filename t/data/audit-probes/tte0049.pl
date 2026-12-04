my $x = 1; sub P::g { shift; $x .= "z"; join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
