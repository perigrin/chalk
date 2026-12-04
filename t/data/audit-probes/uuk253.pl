my @x = (1, 2); my $i = 0; sub g { $x[0] = 9; join ",", map { $_ // "u" } @_ } print g($x[$i]), "\n";
