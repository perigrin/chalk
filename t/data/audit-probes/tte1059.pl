my $x = 1; sub c { do { $_ = 9 for $x; 0 }; "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";
