my $x = 1; sub P::g { shift; do { $_ = 9 for $x; 0 }; join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
