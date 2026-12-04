my $x = 1; sub c { $x = 9; "c" } print sprintf("%s|%s", do { $x }, c()), "\n";
