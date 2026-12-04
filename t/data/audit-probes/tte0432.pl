my $r = {a => 1}; sub c { $r->{a} = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($r->{a}, c()), "\n";
