my $x = 1; my $r = \$x; sub c { $x = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($$r, c()), "\n";
