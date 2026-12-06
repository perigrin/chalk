my $x = "a"; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } do { 1; $x }, c()), "\n";
