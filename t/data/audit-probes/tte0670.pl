my $x = "abc"; sub c { $x = "xyz"; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(substr($x, 0, 1), c()), "\n";
