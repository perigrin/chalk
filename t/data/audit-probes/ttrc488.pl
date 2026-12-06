my %x = (k => 1); sub c { $x{k} = 9; "c" } print %x, c(), "\n";
