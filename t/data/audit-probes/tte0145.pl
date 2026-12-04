our $x = 1; sub c { $x = 9; "c" } print sprintf("%s|%s", $main::x, c()), "\n";
