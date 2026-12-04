my ($s, $y) = ("abc", 0); sub g { $y = 9; "@_" } print g($y = "$s-$s"), "\n";
