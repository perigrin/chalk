my $x = 1; sub lx :lvalue { $x } sub c { $x = 9; "c" } my @l = (lx(), c()); print join(",", map { $_ // "u" } @l), "\n";
