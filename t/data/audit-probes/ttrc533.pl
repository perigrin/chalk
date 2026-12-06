my $x = "a"; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } $x x 1, c()), "\n";
