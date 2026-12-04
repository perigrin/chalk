my $x = "a1"; sub P::g { shift; $x = "b2"; join(",", map { $_ // "u" } @_) } print P->g(($x =~ /(\d)/)), "\n";
