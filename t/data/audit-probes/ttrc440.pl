my %x = (k => 1); sub c { $x{k} = 9; "c" } print delete $x{k}, c(), "\n";
