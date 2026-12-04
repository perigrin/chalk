my $x = [1, 2]; sub w { push @$x, 3 } sub g { "@_" } print g(scalar(@$x), w()), "\n";
