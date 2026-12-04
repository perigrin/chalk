my ($x, $y) = (4, 0); sub g { my @r = @_; $y = 9; "@r|@_" } print g($y = $x + 1), "\n";
