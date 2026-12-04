$_ = 1; my @l = map { $_ // "u" } map({ $_ } $_), do { $_ = 9; "d" }; print join(",", @l), "\n";
