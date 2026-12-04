my @x = (1); sub g { push @x, 9; "@_" } print g($#x), "\n"; my @l = map { $_ } $#x, do { push @x, 9; "d" }; print "@l\n";
