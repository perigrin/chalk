my @x = (1, 2); sub c { push(@x, 9); "c" } print sprintf("%s|%s", $x[-1], c()), "\n";
