my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } local $, = "-"; local $\ = "\n"; print map { @$_ } @x, c();
