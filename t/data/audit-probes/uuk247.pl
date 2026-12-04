my @x = (1, 2); my $i = 0; sub g { $i = 1; join ",", map { $_ // "u" } @_ } print g($x[$i]), "\n";
