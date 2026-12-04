my $x = 1; my $r = \$x; sub P::g { shift; $x = 9; join(",", map { $_ // "u" } @_) } print P->g($$r), "\n";
