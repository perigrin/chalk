local $_ = 1; sub c { $_ = 9; "c" } print sprintf("%s|%s", $_, c()), "\n";
