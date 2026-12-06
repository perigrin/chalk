my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } my @l = (lv(), c()); print join(",", map { $_ // "u" } @l), "\n";
