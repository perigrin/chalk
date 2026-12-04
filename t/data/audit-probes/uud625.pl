$_ = 1; my @l = ($_, $_ = 9); print join(",", map { $_ // "u" } @l), "\n";
