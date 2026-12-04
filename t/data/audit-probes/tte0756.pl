local $_ = 1; sub c { $_ = 9; "c" } sub r { return ($_, c()) } print join(",", map { $_ // "u" } r()), "\n";
