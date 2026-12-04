my $x = 1; my $y = 5; sub P::g { shift; ($x, $y) = ($y, $x); join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
