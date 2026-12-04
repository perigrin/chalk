my $x = "ab"; sub c { $x =~ s/a/Q/; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($x, c()), "\n";
