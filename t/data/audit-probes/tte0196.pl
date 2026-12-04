my @x = (1, 2); sub c { unshift(@x, 9); "c" } print sprintf("%s|%s", $x[0], c()), "\n";
