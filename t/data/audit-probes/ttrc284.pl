my $x = "a"; sub c { $x = 9; "c" } print eval { $x }, c(), "\n";
