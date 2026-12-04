my $x = 0; sub P::g { shift; $x ||= 5; join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
