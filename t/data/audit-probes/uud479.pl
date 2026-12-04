my $x = 1; my $r = \$x; sub g { $$r = 9; join ",", map { $_ // "u" } @_ } print g(${$r}), "\n";
