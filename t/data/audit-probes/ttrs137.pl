my @x = (1, 2); sub three { 3 } my @l = do { (@x, three()) }; print "@l\n";
