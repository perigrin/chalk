our $x = 1; print join(",", map { local $x; $_ // "u" } $x), "\n";
