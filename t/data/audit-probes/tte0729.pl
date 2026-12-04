my $x = "ab"; sub P::g { shift; $x = "CD"; join(",", map { $_ // "u" } @_) } print P->g(lc($x)), "\n";
