my $x = 1; my $r = \$x; sub c { $$r++; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x, c()), "\n";
