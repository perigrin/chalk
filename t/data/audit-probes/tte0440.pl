my $r = {a => 1}; sub P::g { shift; $r->{a} = 9; join(",", map { $_ // "u" } @_) } print P->g($r->{a}), "\n";
