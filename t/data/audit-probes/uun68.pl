my $x = [1, 2]; sub g { push @$x, 9; "@_" } print g(scalar(@$x)), "\n";
