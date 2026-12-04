my $x = "abc"; sub P::g { shift; $x = "xyz"; join(",", map { $_ // "u" } @_) } print P->g(substr($x, 0, 1)), "\n";
