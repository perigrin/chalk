my %x = (k => 1); sub c { $x{k} = 9; "c" } print values %x, c(), "\n";
