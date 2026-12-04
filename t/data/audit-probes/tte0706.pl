my @x = (1, 2); sub c { push(@x, 9); "c" } print sprintf("%s|%s", scalar(@x), c()), "\n";
