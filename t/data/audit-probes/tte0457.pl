my $d = {a => [1]}; sub P::g { shift; $d->{a}[0] = 9; join(",", map { $_ // "u" } @_) } print P->g($d->{a}[0]), "\n";
