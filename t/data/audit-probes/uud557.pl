my $x = \my $y; $y = 1;  sub g { $y = 9; join ",", map { $_ // "u" } @_ } print g($$x), "\n";
