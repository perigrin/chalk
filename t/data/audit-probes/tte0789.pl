my @x = (1, 2); my $r = \@x; sub c { $x[0] = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($$r[0], c()), "\n";
