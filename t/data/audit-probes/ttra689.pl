my @x = (1, 2); sub c { $x[1] = 9; "c" } local $, = "-"; local $\ = "\n"; print reverse @x, c();
