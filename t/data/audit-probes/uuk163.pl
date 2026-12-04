my @x = (1); my $r = \@x; sub g { $x[0] = 9; join ",", map { $_ // "u" } @_ } print g($r->[0]), "\n";
