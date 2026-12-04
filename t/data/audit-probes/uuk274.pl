my %x = (a => 1); my @l = map { $_ // "u" } values %x, do { $x{a} = 9; "d" }; print join(",", @l), "\n";
