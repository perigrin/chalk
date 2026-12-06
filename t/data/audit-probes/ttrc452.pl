my %x = (k => 1); sub c { delete $x{k}; "c" } print exists $x{k}, c(), "\n";
