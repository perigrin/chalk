my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } sub r { return (lv(), c()) } print join(",", map { $_ // "u" } r()), "\n";
