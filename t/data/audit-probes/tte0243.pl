my @x = (1, 2); my $i = 0; sub c { $x[0] = 9; "c" } print join(",", map { $_ // "u" } ($x[$i], c())[0, 1]), "\n";
