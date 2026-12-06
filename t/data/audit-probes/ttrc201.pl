my $x = "a"; my $k = 1; sub c { $x = 9; "c" } print $k ? $x : "d", c(), "\n";
