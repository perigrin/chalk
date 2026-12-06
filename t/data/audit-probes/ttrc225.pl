my $x = "a"; sub c { $x = 9; "c" } print do { 1; $x }, c(), "\n";
