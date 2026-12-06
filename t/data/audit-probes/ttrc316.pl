my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } lv()), "\n";
