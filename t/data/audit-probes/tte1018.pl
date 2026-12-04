my $x = 1; sub P::g { shift; undef($x); join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
