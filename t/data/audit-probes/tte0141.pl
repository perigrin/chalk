our $x = 1; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } ($main::x, c())[0, 1]), "\n";
