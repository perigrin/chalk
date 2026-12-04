my $r = [1, 2]; my $keep = $r; sub c { $r = [7, 8]; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($r->@*, c()), "\n";
