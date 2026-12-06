my $x = "a"; sub c { $x = 9; "c" } print substr($x, 0, 1), c(), "\n";
