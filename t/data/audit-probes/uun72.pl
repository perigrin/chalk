my $x = { a => [1, 2] }; sub g { "@_" } print g(scalar(@{$x->{a}})), g(scalar(keys %$x)), g(scalar(%$x) ? 1 : 0), "\n";
