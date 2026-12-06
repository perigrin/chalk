my $x = "a"; sub c { $x = 9; "c" } print do { $x }, c(), "\n";
