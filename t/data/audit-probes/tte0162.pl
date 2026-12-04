our $x = 1; sub c { ${"x"} = 9; "c" } print sprintf("%s|%s", $x, c()), "\n";
