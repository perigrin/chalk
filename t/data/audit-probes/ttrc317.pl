my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } print join(",", map { $_ // "u" } lv(), c()), "\n";
