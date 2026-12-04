my @x = (1, 2); sub c { push(@x, 9); "c" } my @l = grep { defined } pop(@x), c(); print join(",", map { $_ // "u" } @l), "\n";
