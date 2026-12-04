my %h = (l => [1, 2]); sub g { "@_" } print g(scalar(@{$h{l}})), "\n";
