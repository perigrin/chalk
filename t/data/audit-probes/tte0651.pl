my $x = 1; my $t; sub c { $t = 9; "c" } print join(",", map { $_ // "u" } (($t = $x), c())[0, 1]), "\n";
