my @x = (1, 2); sub c { push(@x, 9); "c" } my @l = map { $$_ } \(scalar(@x), c()); print join(",", map { $_ // "u" } @l), "\n";
