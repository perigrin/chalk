my @x = (1, 2); sub c { push(@x, 9); "c" } print sprintf("%s|%s", pop(@x), c()), "\n";
