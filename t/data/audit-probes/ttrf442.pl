our $x = 1; print join(",", map { local $x = 9; $_ // "u" } $x), "\n";
