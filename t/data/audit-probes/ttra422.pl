my $x = 1; sub c { $x = 9; "c" } print join(",", sort($x, c())), "\n";
