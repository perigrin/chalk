print join(",", map { int($_ / 2) } -3 .. 3), " ", join(",", map { $_ >> 1 } 0 .. 5), "\n";
