my $x = 1; my $rx = \$x; sub g { undef $x; join ",", map { $_ // "u" } @_ } print g($$rx), "\n";
