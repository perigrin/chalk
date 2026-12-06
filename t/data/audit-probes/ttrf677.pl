my %x = (k => 1); print join(",", grep { $x{k} = 9; 1 } values %x), "\n";
