my $x = 1; sub c { undef($x); "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";
