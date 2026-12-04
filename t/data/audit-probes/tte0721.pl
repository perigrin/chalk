my $x = "ab"; sub c { $x = "CD"; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(lc($x), c()), "\n";
