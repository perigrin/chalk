my $x = 1; my $rx = \$x; sub g { undef $$rx; join ",", map { $_ // "u" } @_ } print g($x), "\n";
