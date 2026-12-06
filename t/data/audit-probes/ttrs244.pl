my @x = (5); sub c { $x[0] = 0; "c" } my @l = ($x[0]--, c()); print "@l\n";
