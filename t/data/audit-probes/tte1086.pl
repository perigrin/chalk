my $x = 1; sub w { $_[0] = 9 } sub P::g { shift; w($x); join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
