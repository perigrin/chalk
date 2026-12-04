my @x = (1, 2); my $r = \@x; sub P::g { shift; $x[0] = 9; join(",", map { $_ // "u" } @_) } print P->g($$r[0]), "\n";
