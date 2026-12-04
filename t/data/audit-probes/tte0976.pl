my $x = "a1"; sub c { $x = "b2"; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m(($x =~ /(\d)/), c()), "\n";
