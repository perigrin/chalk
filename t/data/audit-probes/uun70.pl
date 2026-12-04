my $x = [1, 2]; sub g { "@_" } print g(scalar(@$x), 5), g(scalar @{$x}), g(@$x + 0), g($#$x), g(scalar(@$x) + 1), "\n";
