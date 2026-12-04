my $x = [1, 2]; sub g { "@_" } print g(scalar(@{$x})), g(scalar @$x), "\n";
