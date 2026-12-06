my @x = (2, 1); sub c { $x[1] = 9; "c" } print sprintf("%s-%s-%s", sort { $a <=> $b } @x, c(), "z"), "\n";
