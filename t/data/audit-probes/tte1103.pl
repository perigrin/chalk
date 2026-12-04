my $x = "a"; sub P::g { shift; $x x= 2; join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
