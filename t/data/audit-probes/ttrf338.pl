my $x = 1; sub g { my $q = \$x; $$q = 9; join ",", map { $_ // "u" } @_ } print g($x), "\n";
