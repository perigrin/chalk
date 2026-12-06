our $x = 1; print join(",", map { ${"x"} = 9; $_ // "u" } $x), "\n";
