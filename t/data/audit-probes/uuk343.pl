our $x = 1; my $g = \*x; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g($$g), "\n";
