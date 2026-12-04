my $r = [1, 2]; my $keep = $r; sub P::g { shift; $r = [7, 8]; join(",", map { $_ // "u" } @_) } print P->g($r->@*), "\n";
