my $x = 1; sub lx :lvalue { $x } my @l = map { $_ // "u" } lx(), do { $x = 9; "d" }; print join(",", @l), "\n";
