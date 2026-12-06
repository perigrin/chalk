my $x = 1; my $rx = \$x; sub g { $$rx = 9; join ",", map { $_ // "u" } @_ } print g($x), "\n";
