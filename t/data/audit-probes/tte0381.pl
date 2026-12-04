my $r = [1, 2]; sub c { $r->[0] = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($r->[0], c()), "\n";
