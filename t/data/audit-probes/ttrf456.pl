our $x = 1; print join(",", map { $main::x = 9; $_ // "u" } $x), "\n";
