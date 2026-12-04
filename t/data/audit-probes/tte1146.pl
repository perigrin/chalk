my $x = 1; my @q = (\$x); sub c { $x = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(${$q[0]}, c()), "\n";
