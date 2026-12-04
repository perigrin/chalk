my $x = 1; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } (scalar($x), c())[0, 1]), "\n";
