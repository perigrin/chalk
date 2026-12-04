my $x = 1; my $z = 0; sub c { $x = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(($z ? 0 : $x), c()), "\n";
