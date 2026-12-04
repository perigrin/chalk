my @x = (1); my $r = \@x; sub g { $r->[0] = 9; join ",", map { $_ // "u" } @_ } print g(@x), "\n";
