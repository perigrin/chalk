my @x = (1, 2); sub g { "@_" } print g(scalar(@x)), g(scalar(@x), 1), "\n"; sub h { push @x, 9; "@_" } print h(scalar(@x)), "\n";
