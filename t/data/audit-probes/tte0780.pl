my $x = 1; my $z = 5; my $r = \$x; sub P::g { shift; $r = \$z; join(",", map { $_ // "u" } @_) } print P->g($$r), "\n";
