my %x = (a => 1); sub c { $x{b} = 9; "c" } my @l = (scalar(keys %x), c()); print "@l\n";
