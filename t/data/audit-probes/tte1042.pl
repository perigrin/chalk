my $x = 1; my $y = 5; sub c { ($x, $y) = ($y, $x); "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";
