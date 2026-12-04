my %x = (a => 1); my @l = map { $_ // "u" } @x{"a"}, do { $x{a} = 9; "d" }; print join(",", @l), "\n";
