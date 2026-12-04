my ($x, $y) = (4, 0); sub g { $y = 9; "@_" } print g($y = $x . "a"), "\n";
