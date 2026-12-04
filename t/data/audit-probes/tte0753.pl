local $_ = 1; sub c { $_ = 9; "c" } print join(",", map { $_ // "u" } ($_, c())[0, 1]), "\n";
