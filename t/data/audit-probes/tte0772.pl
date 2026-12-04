my $x = 1; my $z = 5; my $r = \$x; sub c { $r = \$z; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($$r, c()), "\n";
