my @x = (2, 1); sub c { $x[1] = 9; "c" } local $, = "-"; local $\ = "\n"; print sort { $a <=> $b } @x, c();
