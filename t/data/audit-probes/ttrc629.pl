my $x = "a"; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } local $_ = $x, c()), "\n";
