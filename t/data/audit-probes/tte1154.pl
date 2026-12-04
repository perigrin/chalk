my $x = 1; my @q = (\$x); sub P::g { shift; $x = 9; join(",", map { $_ // "u" } @_) } print P->g(${$q[0]}), "\n";
