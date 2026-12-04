my @x = (1, 2); my $i = 0; sub c { $x[0] = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x[$i], c()), "\n";
