my $x = 1; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } (($x .= "a"), c())[0, 1]), "\n";
