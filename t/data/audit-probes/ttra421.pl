my $x = 1; sub c { $x = 9; "c" } print join(",", reverse($x, c())), "\n";
