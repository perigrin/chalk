my @x = (1, 2); my $i = 0; sub P::g { shift; $x[0] = 9; join(",", map { $_ // "u" } @_) } print P->g($x[$i]), "\n";
