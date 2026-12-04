my $x = { a => 1 }; sub g { "@_" } print g(scalar(%$x) ? "t" : "f"), g(scalar(keys %$x)), "\n";
