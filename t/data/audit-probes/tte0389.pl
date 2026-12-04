my $r = [1, 2]; sub P::g { shift; $r->[0] = 9; join(",", map { $_ // "u" } @_) } print P->g($r->[0]), "\n";
