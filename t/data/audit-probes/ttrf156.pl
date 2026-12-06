my $x = 1; my $y = 2; sub g { ($x, $y) = ($y, $x); join ",", map { $_ // "u" } @_ } print g($x), "\n";
