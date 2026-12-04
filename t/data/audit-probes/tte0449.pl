my $d = {a => [1]}; sub c { $d->{a}[0] = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($d->{a}[0], c()), "\n";
