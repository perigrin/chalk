my %x = (a => 1); sub g { $x{b} = 9; "@_" } print g(scalar(keys %x)), "\n";
