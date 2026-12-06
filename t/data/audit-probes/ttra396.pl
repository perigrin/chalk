my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = ($x[1], eval { c() }); print "@t\n";
