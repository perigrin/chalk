my $x = 1; my $r = \$x; sub P::g { shift; $$r++; join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
